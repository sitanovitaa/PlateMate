import 'dart:async';
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:platemate/l10n/app_localizations.dart';
import 'package:shimmer/shimmer.dart';
import 'package:uuid/uuid.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_dimensions.dart';
import '../../models/food_model.dart';
import '../../models/food_log_model.dart';
import '../../models/enums/meal_type_enum.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ai_estimation_provider.dart';
import '../../providers/food_search_provider.dart';
import '../../providers/food_log_provider.dart';
import '../../providers/premium_provider.dart';
import '../../router/route_names.dart';
import '../../services/gemini_ai_service.dart';

/// Add Food Screen with 4 tabs: AI, Search, Manual, Photo
///
/// Allows users to add food entries via:
/// - AI estimation from text description
/// - Search from nutrition API
/// - Manual input of nutrition data
/// - AI analysis from food photo (Premium)
class AddFoodScreen extends ConsumerStatefulWidget {
  const AddFoodScreen({super.key});

  @override
  ConsumerState<AddFoodScreen> createState() => _AddFoodScreenState();
}

class _AddFoodScreenState extends ConsumerState<AddFoodScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  // AI Tab Controllers
  final TextEditingController _aiTextController = TextEditingController();
  
  // Search Tab Controllers
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;
  
  // Manual Tab Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _caloriesController = TextEditingController();
  final TextEditingController _proteinController = TextEditingController();
  final TextEditingController _carbsController = TextEditingController();
  final TextEditingController _fatController = TextEditingController();
  final GlobalKey<FormState> _manualFormKey = GlobalKey<FormState>();
  final List<Food> _manualDraftFoods = [];
  
  // Photo Tab State
  File? _selectedPhoto;
  final TextEditingController _photoDescriptionController = TextEditingController();
  bool _isPhotoProcessing = false;
  List<Food> _photoResults = [];
  MealType? _selectedPhotoMealType;
  
  // Common State
  MealType? _selectedMealType;
  MealType? _selectedAIMealType;
  MealType? _selectedSearchMealType;
  final Set<String> _selectedSearchFoodIds = {};
  bool _isSearchMultiSelect = false;
  bool _isSearchBulkSubmitting = false;
  bool _isSubmitting = false;
  bool _isBulkSubmitting = false;
  bool _isPhotoBulkSubmitting = false;

  AppLocalizations get _l10n => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    
    // Listen to search text changes with debounce
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _aiTextController.dispose();
    _searchController.dispose();
    _searchDebounce?.cancel();
    _nameController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    _photoDescriptionController.dispose();
    super.dispose();
  }

  /// Handle search text changes with debounce
  void _onSearchChanged() {
    // Cancel previous timer
    _searchDebounce?.cancel();

    if (_selectedSearchFoodIds.isNotEmpty || _selectedSearchMealType != null) {
      setState(() {
        _selectedSearchFoodIds.clear();
        _selectedSearchMealType = null;
      });
    }

    // Create new timer for 500ms debounce
    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      final query = _searchController.text.trim();
      if (query.isNotEmpty && query.length >= 3) {
        ref
            .read(foodSearchControllerProvider.notifier)
            .searchFood(query, l10n: _l10n);
      }
    });
  }

  /// Show snackbar message
  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _clearSearchSelection() {
    if (_selectedSearchFoodIds.isEmpty && _selectedSearchMealType == null) {
      return;
    }
    setState(() {
      _selectedSearchFoodIds.clear();
      _selectedSearchMealType = null;
    });
  }

  void _toggleSearchSelection(Food food) {
    setState(() {
      if (_selectedSearchFoodIds.contains(food.id)) {
        _selectedSearchFoodIds.remove(food.id);
      } else {
        _selectedSearchFoodIds.add(food.id);
      }
    });
  }

  void _clearManualForm() {
    _nameController.clear();
    _caloriesController.clear();
    _proteinController.clear();
    _carbsController.clear();
    _fatController.clear();
    _manualFormKey.currentState?.reset();
  }

  void _addManualDraft() {
    if (!_manualFormKey.currentState!.validate()) {
      return;
    }

    final calories = double.parse(_caloriesController.text.trim());
    final protein = _proteinController.text.trim().isEmpty
        ? 0.0
        : double.parse(_proteinController.text.trim());
    final carbs = _carbsController.text.trim().isEmpty
        ? 0.0
        : double.parse(_carbsController.text.trim());
    final fat = _fatController.text.trim().isEmpty
        ? 0.0
        : double.parse(_fatController.text.trim());

    final food = Food(
      id: const Uuid().v4(),
      name: _nameController.text.trim(),
      calories: calories,
      protein: protein,
      carbs: carbs,
      fat: fat,
      servingSize: _l10n.servingSizeSingle,
    );

    setState(() {
      _manualDraftFoods.add(food);
      _clearManualForm();
    });

    _showSnackBar(_l10n.draftAdded);
  }

  void _removeManualDraft(String id) {
    setState(() {
      _manualDraftFoods.removeWhere((food) => food.id == id);
    });
  }

  void _removeAIResult(String id) {
    ref.read(aiEstimationControllerProvider.notifier).removeResult(id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_l10n.addFoodTitle),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textWhite,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.textWhite,
          indicatorWeight: 3,
          labelColor: AppColors.textWhite,
          unselectedLabelColor: AppColors.textWhite.withOpacity(0.7),
          labelStyle: const TextStyle(
            fontSize: AppDimensions.fontBodyMd,
            fontWeight: FontWeight.bold,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: AppDimensions.fontBodyMd,
            fontWeight: FontWeight.normal,
          ),
          tabs: [
            Tab(text: _l10n.addFoodTabAi),
            Tab(text: _l10n.addFoodTabSearch),
            Tab(text: _l10n.addFoodTabManual),
            Tab(text: _l10n.addFoodTabPhoto),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAITab(),
          _buildSearchTab(),
          _buildManualTab(),
          _buildPhotoTab(),
        ],
      ),
    );
  }

  /// Build AI Estimation Tab
  Widget _buildAITab() {
    final aiState = ref.watch(aiEstimationControllerProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Info Card
          Container(
            padding: const EdgeInsets.all(AppDimensions.spacingMd),
            decoration: BoxDecoration(
              color: AppColors.infoLight.withOpacity(0.1),
              borderRadius: AppDimensions.borderRadiusLg,
              border: Border.all(
                color: AppColors.infoLight.withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: AppColors.info,
                  size: AppDimensions.iconMd,
                ),
                const SizedBox(width: AppDimensions.spacingMd),
                Expanded(
                  child: Text(
                    _l10n.addFoodAiInfo,
                    style: TextStyle(
                      fontSize: AppDimensions.fontBodySm,
                      color: AppColors.info,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimensions.spacingLg),

          // AI Input TextField
          TextField(
            controller: _aiTextController,
            maxLines: 5,
            decoration: InputDecoration(
              hintText: _l10n.addFoodAiHint,
              hintStyle: TextStyle(
                color: AppColors.textHint,
                fontSize: AppDimensions.fontBodyMd,
              ),
              border: OutlineInputBorder(
                borderRadius: AppDimensions.borderRadiusLg,
                borderSide: BorderSide(color: AppColors.divider),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: AppDimensions.borderRadiusLg,
                borderSide: BorderSide(color: AppColors.divider),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: AppDimensions.borderRadiusLg,
                borderSide: BorderSide(color: AppColors.primary, width: 2),
              ),
              filled: true,
              fillColor: AppColors.surfaceLight,
              contentPadding: const EdgeInsets.all(AppDimensions.spacingMd),
            ),
          ),
          const SizedBox(height: AppDimensions.spacingLg),

          // Estimate Button
          SizedBox(
            height: AppDimensions.buttonHeightMd,
            child: ElevatedButton(
              onPressed: aiState.isProcessing
                  ? null
                  : () => _handleAIEstimation(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.textWhite,
                disabledBackgroundColor: AppColors.textDisabled,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: AppDimensions.borderRadiusLg,
                ),
              ),
              child: aiState.isProcessing
                  ? const SizedBox(
                      height: AppDimensions.iconMd,
                      width: AppDimensions.iconMd,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(AppColors.textWhite),
                      ),
                    )
                  : Text(
                      _l10n.addFoodEstimateButton,
                      style: const TextStyle(
                        fontSize: AppDimensions.fontBodyLg,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: AppDimensions.spacingLg),

          // Results or Error
          if (aiState.isProcessing)
            _buildLoadingIndicator()
          else if (aiState.error != null)
            _buildErrorState(
              message: aiState.error!,
              onRetry: () => _handleAIEstimation(),
            )
          else if (aiState.results.isNotEmpty)
            _buildAIResults(aiState.results)
          else if (_aiTextController.text.trim().isEmpty)
            _buildEmptyState(
              icon: Icons.psychology,
              message: _l10n.addFoodAiEmptyPrompt,
            ),
        ],
      ),
    );
  }

  /// Build Search Tab
  Widget _buildSearchTab() {
    final searchState = ref.watch(foodSearchControllerProvider);
    final selectedFoods = searchState.results
        .where((food) => _selectedSearchFoodIds.contains(food.id))
        .toList();

    return Column(
      children: [
        // Search Bar
        Container(
          padding: const EdgeInsets.all(AppDimensions.spacingLg),
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            boxShadow: [
              BoxShadow(
                color: AppColors.shadow,
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: _l10n.addFoodSearchHint,
                  hintStyle: TextStyle(
                    color: AppColors.textHint,
                    fontSize: AppDimensions.fontBodyMd,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: AppColors.primary,
                    size: AppDimensions.iconMd,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(
                            Icons.clear,
                            color: AppColors.textSecondary,
                            size: AppDimensions.iconMd,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            ref
                                .read(foodSearchControllerProvider.notifier)
                                .clearSearch();
                            _clearSearchSelection();
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: AppDimensions.borderRadiusLg,
                    borderSide: BorderSide(color: AppColors.divider),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: AppDimensions.borderRadiusLg,
                    borderSide: BorderSide(color: AppColors.divider),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: AppDimensions.borderRadiusLg,
                    borderSide: BorderSide(color: AppColors.primary, width: 2),
                  ),
                  filled: true,
                  fillColor: AppColors.surfaceLight,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spacingMd,
                    vertical: AppDimensions.spacingMd,
                  ),
                ),
              ),
              const SizedBox(height: AppDimensions.spacingSm),
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Icon(
                          Icons.playlist_add_check,
                          size: AppDimensions.iconSm,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: AppDimensions.spacingSm),
                        Text(
                          _l10n.addFoodSelectMultiple,
                          style: TextStyle(
                            fontSize: AppDimensions.fontBodySm,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (_selectedSearchFoodIds.isNotEmpty) ...[
                          const SizedBox(width: AppDimensions.spacingSm),
                          Text(
                            _l10n.addFoodSelectedCount(
                              _selectedSearchFoodIds.length,
                            ),
                            style: TextStyle(
                              fontSize: AppDimensions.fontBodySm,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Switch(
                    value: _isSearchMultiSelect,
                    activeColor: AppColors.primary,
                    onChanged: (value) {
                      setState(() {
                        _isSearchMultiSelect = value;
                      });
                      if (!value) {
                        _clearSearchSelection();
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),

        // Search Results
        Expanded(
          child: _buildSearchResults(searchState),
        ),

        if (_isSearchMultiSelect && searchState.results.isNotEmpty)
          _buildSearchBulkActions(selectedFoods),
      ],
    );
  }

  /// Build Manual Input Tab
  Widget _buildManualTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.spacingLg),
      child: Form(
        key: _manualFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Food Name
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: _l10n.manualFoodNameLabel,
                hintText: _l10n.manualFoodNameHint,
                prefixIcon: const Icon(Icons.restaurant),
                border: OutlineInputBorder(
                  borderRadius: AppDimensions.borderRadiusLg,
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return _l10n.manualFoodNameRequired;
                }
                return null;
              },
            ),
            const SizedBox(height: AppDimensions.spacingLg),

            // Calories
            TextFormField(
              controller: _caloriesController,
              decoration: InputDecoration(
                labelText: _l10n.manualCaloriesLabel,
                hintText: '0',
                prefixIcon: const Icon(Icons.local_fire_department),
                border: OutlineInputBorder(
                  borderRadius: AppDimensions.borderRadiusLg,
                ),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return _l10n.manualCaloriesRequired;
                }
                final calories = double.tryParse(value);
                if (calories == null || calories < 0) {
                  return _l10n.manualCaloriesPositive;
                }
                return null;
              },
            ),
            const SizedBox(height: AppDimensions.spacingLg),

            // Protein
            TextFormField(
              controller: _proteinController,
              decoration: InputDecoration(
                labelText: _l10n.manualProteinLabel,
                hintText: '0',
                prefixIcon: const Icon(Icons.egg),
                border: OutlineInputBorder(
                  borderRadius: AppDimensions.borderRadiusLg,
                ),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value != null && value.trim().isNotEmpty) {
                  final protein = double.tryParse(value);
                  if (protein == null || protein < 0) {
                    return _l10n.manualProteinPositive;
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: AppDimensions.spacingLg),

            // Carbohydrates
            TextFormField(
              controller: _carbsController,
              decoration: InputDecoration(
                labelText: _l10n.manualCarbsLabel,
                hintText: '0',
                prefixIcon: const Icon(Icons.grain),
                border: OutlineInputBorder(
                  borderRadius: AppDimensions.borderRadiusLg,
                ),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value != null && value.trim().isNotEmpty) {
                  final carbs = double.tryParse(value);
                  if (carbs == null || carbs < 0) {
                    return _l10n.manualCarbsPositive;
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: AppDimensions.spacingLg),

            // Fat
            TextFormField(
              controller: _fatController,
              decoration: InputDecoration(
                labelText: _l10n.manualFatLabel,
                hintText: '0',
                prefixIcon: const Icon(Icons.water_drop),
                border: OutlineInputBorder(
                  borderRadius: AppDimensions.borderRadiusLg,
                ),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value != null && value.trim().isNotEmpty) {
                  final fat = double.tryParse(value);
                  if (fat == null || fat < 0) {
                    return _l10n.manualFatPositive;
                  }
                }
                return null;
              },
            ),

            const SizedBox(height: AppDimensions.spacingLg),

            // Add to draft list
            SizedBox(
              height: AppDimensions.buttonHeightMd,
              child: OutlinedButton.icon(
                onPressed: _isSubmitting ? null : _addManualDraft,
                icon: const Icon(Icons.add),
                label: Text(_l10n.manualAddToList),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: AppDimensions.borderRadiusLg,
                  ),
                ),
              ),
            ),

            if (_manualDraftFoods.isNotEmpty) ...[
              const SizedBox(height: AppDimensions.spacingLg),
              _buildManualDraftList(),
            ],

            const SizedBox(height: AppDimensions.spacingXl),

            // Meal Type Selector
            Text(
              _l10n.manualAddToMealLabel,
              style: const TextStyle(
                fontSize: AppDimensions.fontBodyLg,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            Wrap(
              spacing: AppDimensions.spacingMd,
              runSpacing: AppDimensions.spacingMd,
              children: MealType.values.map((mealType) {
                final isSelected = _selectedMealType == mealType;
                return _buildMealTypeChip(
                  mealType: mealType,
                  isSelected: isSelected,
                  onTap: () {
                    setState(() {
                      _selectedMealType = mealType;
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: AppDimensions.spacingXl),

            // Save Button
            SizedBox(
              height: AppDimensions.buttonHeightLg,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _handleManualSave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.textWhite,
                  disabledBackgroundColor: AppColors.textDisabled,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: AppDimensions.borderRadiusLg,
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: AppDimensions.iconMd,
                        width: AppDimensions.iconMd,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(AppColors.textWhite),
                        ),
                      )
                    : Text(
                        _manualDraftFoods.isEmpty
                            ? _l10n.btnSave
                            : _l10n.saveAllCount(_manualDraftFoods.length),
                        style: const TextStyle(
                          fontSize: AppDimensions.fontBodyLg,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build Photo Scan Tab (Premium)
  Widget _buildPhotoTab() {
    final isPremium = ref.watch(mockIsPremiumProvider);

    // Show premium lock for non-premium users
    if (!isPremium) {
      return _buildPhotoPremiumLock();
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Info Card
          Container(
            padding: const EdgeInsets.all(AppDimensions.spacingMd),
            decoration: BoxDecoration(
              color: AppColors.primaryLight.withOpacity(0.1),
              borderRadius: AppDimensions.borderRadiusLg,
              border: Border.all(
                color: AppColors.primary.withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.camera_alt,
                  color: AppColors.primary,
                  size: AppDimensions.iconMd,
                ),
                const SizedBox(width: AppDimensions.spacingMd),
                Expanded(
                  child: Text(
                    _l10n.addFoodPhotoInfo,
                    style: TextStyle(
                      fontSize: AppDimensions.fontBodySm,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimensions.spacingLg),

          // Photo Selection Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isPhotoProcessing
                      ? null
                      : () => _pickPhotoFromGallery(),
                  icon: const Icon(Icons.photo_library),
                  label: Text(_l10n.addFoodSelectPhoto),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppDimensions.borderRadiusLg,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppDimensions.spacingMd),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isPhotoProcessing
                      ? null
                      : () => _takePhotoFromCamera(),
                  icon: const Icon(Icons.camera_alt),
                  label: Text(_l10n.addFoodTakePhoto),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.textWhite,
                    disabledBackgroundColor: AppColors.textDisabled,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: AppDimensions.borderRadiusLg,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingLg),

          // Photo Preview
          if (_selectedPhoto != null) ...[
            Container(
              width: double.infinity,
              height: 250,
              decoration: BoxDecoration(
                borderRadius: AppDimensions.borderRadiusLg,
                border: Border.all(
                  color: AppColors.primary,
                  width: 2,
                ),
              ),
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: AppDimensions.borderRadiusLg,
                    child: Image.file(
                      _selectedPhoto!,
                      width: double.infinity,
                      height: 250,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: AppDimensions.spacingSm,
                    right: AppDimensions.spacingSm,
                    child: IconButton(
                      icon: const Icon(
                        Icons.close,
                        color: AppColors.textWhite,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black54,
                      ),
                      onPressed: () {
                        setState(() {
                          _selectedPhoto = null;
                          _photoResults.clear();
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.spacingLg),

            // Optional Description
            TextField(
              controller: _photoDescriptionController,
              decoration: InputDecoration(
                hintText: _l10n.addFoodPhotoHint,
                hintStyle: TextStyle(
                  color: AppColors.textHint,
                  fontSize: AppDimensions.fontBodyMd,
                ),
                prefixIcon: const Icon(Icons.description),
                border: OutlineInputBorder(
                  borderRadius: AppDimensions.borderRadiusLg,
                  borderSide: BorderSide(color: AppColors.divider),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: AppDimensions.borderRadiusLg,
                  borderSide: BorderSide(color: AppColors.divider),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: AppDimensions.borderRadiusLg,
                  borderSide: BorderSide(color: AppColors.primary, width: 2),
                ),
                filled: true,
                fillColor: AppColors.surfaceLight,
                contentPadding: const EdgeInsets.all(AppDimensions.spacingMd),
              ),
            ),
            const SizedBox(height: AppDimensions.spacingLg),

            // Analyze Button
            SizedBox(
              height: AppDimensions.buttonHeightMd,
              child: ElevatedButton(
                onPressed: _isPhotoProcessing
                    ? null
                    : () => _handlePhotoAnalysis(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.textWhite,
                  disabledBackgroundColor: AppColors.textDisabled,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: AppDimensions.borderRadiusLg,
                  ),
                ),
                child: _isPhotoProcessing
                    ? const SizedBox(
                        height: AppDimensions.iconMd,
                        width: AppDimensions.iconMd,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(AppColors.textWhite),
                        ),
                      )
                    : Text(
                        _l10n.addFoodAnalyzePhoto,
                        style: const TextStyle(
                          fontSize: AppDimensions.fontBodyLg,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: AppDimensions.spacingLg),
          ],

          // Results or Empty State
          if (_isPhotoProcessing)
            _buildLoadingIndicator()
          else if (_photoResults.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _l10n.aiResultsTitle(_photoResults.length),
                  style: const TextStyle(
                    fontSize: AppDimensions.fontBodyLg,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppDimensions.spacingMd),
                _buildPhotoBulkActions(_photoResults),
                const SizedBox(height: AppDimensions.spacingLg),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _photoResults.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: AppDimensions.spacingMd),
                  itemBuilder: (context, index) {
                    return _buildFoodCard(_photoResults[index]);
                  },
                ),
              ],
            )
          else if (_selectedPhoto == null)
            _buildEmptyState(
              icon: Icons.camera_alt,
              message: _l10n.addFoodPhotoEmptyPrompt,
            ),
        ],
      ),
    );
  }

  /// Build Premium Lock for Photo Tab
  Widget _buildPhotoPremiumLock() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.spacingXl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.secondaryLight.withOpacity(0.2),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.secondaryLight,
                  width: 3,
                ),
              ),
              child: const Icon(
                Icons.lock,
                size: 48,
                color: AppColors.secondaryLight,
              ),
            ),
            const SizedBox(height: AppDimensions.spacingLg),
            Text(
              _l10n.premiumPhotoLockTitle,
              style: const TextStyle(
                fontSize: AppDimensions.fontH4,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimensions.spacingMd),
            Text(
              _l10n.premiumPhotoLockMessage,
              style: const TextStyle(
                fontSize: AppDimensions.fontBodyLg,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimensions.spacingXl),
            SizedBox(
              width: double.infinity,
              height: AppDimensions.buttonHeightLg,
              child: ElevatedButton.icon(
                onPressed: () => context.push(RouteNames.premium),
                icon: const Icon(Icons.workspace_premium),
                label: Text(_l10n.premiumPhotoLockUpgrade),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondaryLight,
                  foregroundColor: AppColors.textWhite,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: AppDimensions.borderRadiusLg,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build Photo Bulk Actions
  Widget _buildPhotoBulkActions(List<Food> foods) {
    final isEnabled = _selectedPhotoMealType != null && !_isPhotoBulkSubmitting;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _l10n.addToMeal,
          style: const TextStyle(
            fontSize: AppDimensions.fontBodyLg,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppDimensions.spacingMd),
        Wrap(
          spacing: AppDimensions.spacingMd,
          runSpacing: AppDimensions.spacingMd,
          children: MealType.values.map((mealType) {
            final isSelected = _selectedPhotoMealType == mealType;
            return _buildMealTypeChip(
              mealType: mealType,
              isSelected: isSelected,
              onTap: () {
                setState(() {
                  _selectedPhotoMealType = mealType;
                });
              },
            );
          }).toList(),
        ),
        const SizedBox(height: AppDimensions.spacingMd),
        SizedBox(
          height: AppDimensions.buttonHeightMd,
          child: ElevatedButton(
            onPressed: isEnabled ? () => _handlePhotoBulkAdd(foods) : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.textWhite,
              disabledBackgroundColor: AppColors.textDisabled,
              elevation: isEnabled ? 2 : 0,
              shape: RoundedRectangleBorder(
                borderRadius: AppDimensions.borderRadiusLg,
              ),
            ),
            child: _isPhotoBulkSubmitting
                ? const SizedBox(
                    height: AppDimensions.iconMd,
                    width: AppDimensions.iconMd,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(AppColors.textWhite),
                    ),
                  )
                : Text(
                    _l10n.addAllCount(foods.length),
                    style: const TextStyle(
                      fontSize: AppDimensions.fontBodyMd,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  /// Pick photo from gallery
  Future<void> _pickPhotoFromGallery() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image != null && mounted) {
        setState(() {
          _selectedPhoto = File(image.path);
          _photoResults.clear();
        });
      }
    } catch (e) {
      _showSnackBar(_l10n.errorWithDetails(e.toString()), isError: true);
    }
  }

  /// Take photo from camera
  Future<void> _takePhotoFromCamera() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (image != null && mounted) {
        setState(() {
          _selectedPhoto = File(image.path);
          _photoResults.clear();
        });
      }
    } catch (e) {
      _showSnackBar(_l10n.errorWithDetails(e.toString()), isError: true);
    }
  }

  /// Handle photo analysis with AI
  Future<void> _handlePhotoAnalysis() async {
    if (_selectedPhoto == null) {
      _showSnackBar(_l10n.addFoodPhotoEmptyPrompt, isError: true);
      return;
    }

    final isPremium = ref.read(mockIsPremiumProvider);
    if (!isPremium) {
      _showPremiumUpgradeDialog();
      return;
    }

    setState(() {
      _isPhotoProcessing = true;
    });

    try {
      final description = _photoDescriptionController.text.trim();
      final foods = await GeminiAIService.instance.estimateFoodFromImage(
        _selectedPhoto!,
        description: description.isEmpty ? null : description,
      );

      if (!mounted) return;

      setState(() {
        _photoResults = foods;
        _isPhotoProcessing = false;
      });

      if (foods.isEmpty) {
        _showSnackBar(_l10n.noFoodDetected, isError: true);
      } else {
        _showSnackBar(_l10n.photoAnalysisSuccess);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isPhotoProcessing = false;
      });
      _showSnackBar(_l10n.errorWithDetails(e.toString()), isError: true);
    }
  }

  /// Handle Photo Bulk Add
  Future<void> _handlePhotoBulkAdd(List<Food> foods) async {
    if (_selectedPhotoMealType == null) {
      _showSnackBar(_l10n.selectMealType, isError: true);
      return;
    }

    final user = ref.read(currentUserProvider);
    if (user == null) {
      _showSnackBar(_l10n.loginRequired, isError: true);
      return;
    }

    if (foods.isEmpty) {
      _showSnackBar(_l10n.noFoodsToAdd, isError: true);
      return;
    }

    setState(() {
      _isPhotoBulkSubmitting = true;
    });

    try {
      final now = DateTime.now();
      final logs = foods
          .map(
            (food) => FoodLog(
              id: const Uuid().v4(),
              userId: user.id,
              foodName: food.name,
              calories: food.calories,
              protein: food.protein,
              carbs: food.carbs,
              fat: food.fat,
              servingSize: food.servingSize,
              mealType: _selectedPhotoMealType!,
              loggedAt: now,
              createdAt: now,
            ),
          )
          .toList();

      final controller = ref.read(foodLogControllerProvider.notifier);
      final success = await controller.addFoodLogs(logs, l10n: _l10n);

      if (!mounted) return;

      if (success) {
        _showSnackBar(_l10n.addFoodLogSuccess);
        context.pop();
      } else {
        final error = ref.read(foodLogControllerProvider).error;
        _showSnackBar(error ?? _l10n.addFoodLogFailed, isError: true);
      }
    } catch (e) {
      if (!mounted) return;
      _showSnackBar(_l10n.errorWithDetails(e.toString()), isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isPhotoBulkSubmitting = false;
        });
      }
    }
  }

  /// Show premium upgrade dialog
  void _showPremiumUpgradeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.workspace_premium,
              color: AppColors.secondaryLight,
            ),
            const SizedBox(width: AppDimensions.spacingSm),
            Text(_l10n.premiumPhotoFeatureTitle),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_l10n.premiumPhotoFeatureDesc),
            const SizedBox(height: AppDimensions.spacingMd),
            Text(
              _l10n.premiumPhotoUnlockAll,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(_l10n.btnCancel),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.push(RouteNames.premium);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.secondaryLight,
            ),
            child: Text(_l10n.premiumPhotoLockUpgrade),
          ),
        ],
      ),
    );
  }

  /// Build meal type chip
  Widget _buildMealTypeChip({
    required MealType mealType,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppDimensions.borderRadiusLg,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingLg,
          vertical: AppDimensions.spacingMd,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary
              : AppColors.primaryLight.withOpacity(0.1),
          borderRadius: AppDimensions.borderRadiusLg,
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : AppColors.primaryLight.withOpacity(0.3),
            width: 1.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              mealType.icon,
              size: AppDimensions.iconMd,
              color: isSelected ? AppColors.textWhite : AppColors.primary,
            ),
            const SizedBox(width: AppDimensions.spacingSm),
            Text(
              mealType.label(_l10n),
              style: TextStyle(
                fontSize: AppDimensions.fontBodyMd,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? AppColors.textWhite : AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildManualDraftList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _l10n.draftListTitle(_manualDraftFoods.length),
          style: const TextStyle(
            fontSize: AppDimensions.fontBodyLg,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppDimensions.spacingMd),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _manualDraftFoods.length,
          separatorBuilder: (context, index) =>
              const SizedBox(height: AppDimensions.spacingSm),
          itemBuilder: (context, index) {
            final food = _manualDraftFoods[index];
            return Card(
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: AppDimensions.borderRadiusLg,
              ),
              child: ListTile(
                title: Text(
                  food.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                subtitle: Text(
                  '${food.calories.toStringAsFixed(0)} ${_l10n.unitCal} - '
                  '${_l10n.macroProteinShort} ${food.protein.toStringAsFixed(1)}${_l10n.unitGram} - '
                  '${_l10n.macroCarbsShort} ${food.carbs.toStringAsFixed(1)}${_l10n.unitGram} - '
                  '${_l10n.macroFatShort} ${food.fat.toStringAsFixed(1)}${_l10n.unitGram}',

                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppDimensions.fontBodySm,
                  ),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.close, color: AppColors.error),
                  onPressed: () => _removeManualDraft(food.id),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  /// Build AI results list
  Widget _buildAIResults(List<Food> foods) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _l10n.aiResultsTitle(foods.length),
          style: const TextStyle(
            fontSize: AppDimensions.fontBodyLg,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppDimensions.spacingMd),
        _buildAIBulkActions(foods),
        const SizedBox(height: AppDimensions.spacingLg),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: foods.length,
          separatorBuilder: (context, index) =>
              const SizedBox(height: AppDimensions.spacingMd),
          itemBuilder: (context, index) {
            final food = foods[index];
            return _buildFoodCard(
              food,
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline, color: AppColors.error),
                tooltip: _l10n.btnDelete,
                onPressed: () => _removeAIResult(food.id),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSearchBulkActions(List<Food> selectedFoods) {
    final hasSelection = selectedFoods.isNotEmpty;
    final isEnabled =
        hasSelection && _selectedSearchMealType != null && !_isSearchBulkSubmitting;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.spacingLg),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 6,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            hasSelection
                ? _l10n.addSelectedToMeal(selectedFoods.length)
                : _l10n.selectFoodFirst,
            style: const TextStyle(
              fontSize: AppDimensions.fontBodyLg,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          Wrap(
            spacing: AppDimensions.spacingMd,
            runSpacing: AppDimensions.spacingMd,
            children: MealType.values.map((mealType) {
              final isSelected = _selectedSearchMealType == mealType;
              return _buildMealTypeChip(
                mealType: mealType,
                isSelected: isSelected,
                onTap: () {
                  setState(() {
                    _selectedSearchMealType = mealType;
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          SizedBox(
            height: AppDimensions.buttonHeightMd,
            child: ElevatedButton(
              onPressed: isEnabled ? () => _handleSearchBulkAdd(selectedFoods) : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.textWhite,
                disabledBackgroundColor: AppColors.textDisabled,
                elevation: isEnabled ? 2 : 0,
                shape: RoundedRectangleBorder(
                  borderRadius: AppDimensions.borderRadiusLg,
                ),
              ),
              child: _isSearchBulkSubmitting
                  ? const SizedBox(
                      height: AppDimensions.iconMd,
                      width: AppDimensions.iconMd,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(AppColors.textWhite),
                      ),
                    )
                  : Text(
                      _l10n.addSelectedCount(selectedFoods.length),
                      style: const TextStyle(
                        fontSize: AppDimensions.fontBodyMd,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAIBulkActions(List<Food> foods) {
    final isEnabled = _selectedAIMealType != null && !_isBulkSubmitting;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _l10n.addToMeal,
          style: const TextStyle(
            fontSize: AppDimensions.fontBodyLg,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppDimensions.spacingMd),
        Wrap(
          spacing: AppDimensions.spacingMd,
          runSpacing: AppDimensions.spacingMd,
          children: MealType.values.map((mealType) {
            final isSelected = _selectedAIMealType == mealType;
            return _buildMealTypeChip(
              mealType: mealType,
              isSelected: isSelected,
              onTap: () {
                setState(() {
                  _selectedAIMealType = mealType;
                });
              },
            );
          }).toList(),
        ),
        const SizedBox(height: AppDimensions.spacingMd),
        SizedBox(
          height: AppDimensions.buttonHeightMd,
          child: ElevatedButton(
            onPressed: isEnabled ? () => _handleAIBulkAdd(foods) : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.textWhite,
              disabledBackgroundColor: AppColors.textDisabled,
              elevation: isEnabled ? 2 : 0,
              shape: RoundedRectangleBorder(
                borderRadius: AppDimensions.borderRadiusLg,
              ),
            ),
            child: _isBulkSubmitting
                ? const SizedBox(
                    height: AppDimensions.iconMd,
                    width: AppDimensions.iconMd,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(AppColors.textWhite),
                    ),
                  )
                : Text(
                    _l10n.addAllCount(foods.length),
                    style: const TextStyle(
                      fontSize: AppDimensions.fontBodyMd,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  /// Build search results
  Widget _buildSearchResults(FoodSearchState searchState) {
    if (searchState.isLoading) {
      return _buildShimmerLoading();
    }

    if (searchState.error != null) {
      return _buildErrorState(
        message: searchState.error!,
        onRetry: () {
          if (searchState.query.isNotEmpty) {
            ref
                .read(foodSearchControllerProvider.notifier)
                .searchFood(searchState.query, l10n: _l10n);
          }
        },
      );
    }

    if (searchState.results.isEmpty && searchState.query.isEmpty) {
      return _buildEmptyState(
        icon: Icons.search,
        message: _l10n.searchPrompt,
      );
    }

    if (searchState.results.isEmpty && searchState.query.isNotEmpty) {
      return _buildEmptyState(
        icon: Icons.search_off,
        message: _l10n.searchNoResults(searchState.query),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppDimensions.spacingLg),
      itemCount: searchState.results.length,
      separatorBuilder: (context, index) =>
          const SizedBox(height: AppDimensions.spacingMd),
      itemBuilder: (context, index) {
        final food = searchState.results[index];
        final isSelected = _selectedSearchFoodIds.contains(food.id);

        if (_isSearchMultiSelect) {
          return _buildFoodCard(
            food,
            isSelected: isSelected,
            onTap: _isSearchBulkSubmitting
                ? null
                : () => _toggleSearchSelection(food),
            trailing: Checkbox(
              value: isSelected,
              onChanged: _isSearchBulkSubmitting
                  ? null
                  : (_) => _toggleSearchSelection(food),
              activeColor: AppColors.primary,
            ),
          );
        }

        return _buildFoodCard(food);
      },
    );
  }

  /// Build food card
  Widget _buildFoodCard(
    Food food, {
    VoidCallback? onTap,
    Widget? trailing,
    bool isSelected = false,
  }) {
    final pixelRatio = MediaQuery.of(context).devicePixelRatio;
    final cacheSize = (60 * pixelRatio).round();
    final trailingWidget = trailing ??
        const Icon(
          Icons.chevron_right,
          color: AppColors.textSecondary,
        );

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: AppDimensions.borderRadiusLg,
        side: isSelected
            ? const BorderSide(color: AppColors.primary, width: 1.5)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap ?? () => _navigateToFoodDetail(food),
        borderRadius: AppDimensions.borderRadiusLg,
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.spacingMd),
          child: Row(
            children: [
              // Food Image or Icon
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight.withOpacity(0.2),
                  borderRadius: AppDimensions.borderRadiusMd,
                ),
                child: food.imageUrl != null && food.imageUrl!.isNotEmpty
                    ? ClipRRect(
                        borderRadius: AppDimensions.borderRadiusMd,
                        child: CachedNetworkImage(
                          imageUrl: food.imageUrl!,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          memCacheWidth: cacheSize,
                          memCacheHeight: cacheSize,
                          placeholder: (context, url) => const Center(
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                          errorWidget: (context, url, error) => const Icon(
                            Icons.restaurant,
                            color: AppColors.primary,
                            size: AppDimensions.iconLg,
                          ),
                        ),
                      )
                    : const Icon(
                        Icons.restaurant,
                        color: AppColors.primary,
                        size: AppDimensions.iconLg,
                      ),
              ),
              const SizedBox(width: AppDimensions.spacingMd),

              // Food Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      food.name,
                      style: const TextStyle(
                        fontSize: AppDimensions.fontBodyLg,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppDimensions.spacingXs),
                    Text(
                      '${food.calories.toStringAsFixed(0)} ${_l10n.unitCal} - ${food.servingSize}',
                      style: const TextStyle(
                        fontSize: AppDimensions.fontBodySm,
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppDimensions.spacingXs),
                    Wrap(
                      spacing: AppDimensions.spacingSm,
                      runSpacing: AppDimensions.spacingXs,
                      children: [
                        _buildNutrientBadge(
                          '${_l10n.macroProteinShort}: ${food.protein.toStringAsFixed(1)}${_l10n.unitGram}',
                          AppColors.error,
                        ),
                        _buildNutrientBadge(
                          '${_l10n.macroCarbsShort}: ${food.carbs.toStringAsFixed(1)}${_l10n.unitGram}',
                          AppColors.warning,
                        ),
                        _buildNutrientBadge(
                          '${_l10n.macroFatShort}: ${food.fat.toStringAsFixed(1)}${_l10n.unitGram}',
                          AppColors.info,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Trailing Icon
              trailingWidget,
            ],
          ),
        ),
      ),
    );
  }

  /// Build nutrient badge
  Widget _buildNutrientBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingSm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: AppDimensions.borderRadiusSm,
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: AppDimensions.fontCaption,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// Build shimmer loading
  Widget _buildShimmerLoading() {
    return ListView.separated(
      padding: const EdgeInsets.all(AppDimensions.spacingLg),
      itemCount: 5,
      separatorBuilder: (context, index) =>
          const SizedBox(height: AppDimensions.spacingMd),
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: AppColors.divider,
          highlightColor: AppColors.surfaceLight,
          child: Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: AppDimensions.borderRadiusLg,
            ),
            child: Container(
              padding: const EdgeInsets.all(AppDimensions.spacingMd),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLight,
                      borderRadius: AppDimensions.borderRadiusMd,
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spacingMd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          height: 16,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceLight,
                            borderRadius: AppDimensions.borderRadiusSm,
                          ),
                        ),
                        const SizedBox(height: AppDimensions.spacingSm),
                        Container(
                          width: 150,
                          height: 12,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceLight,
                            borderRadius: AppDimensions.borderRadiusSm,
                          ),
                        ),
                        const SizedBox(height: AppDimensions.spacingSm),
                        Row(
                          children: [
                            Container(
                              width: 50,
                              height: 12,
                              decoration: BoxDecoration(
                                color: AppColors.surfaceLight,
                                borderRadius: AppDimensions.borderRadiusSm,
                              ),
                            ),
                            const SizedBox(width: AppDimensions.spacingSm),
                            Container(
                              width: 50,
                              height: 12,
                              decoration: BoxDecoration(
                                color: AppColors.surfaceLight,
                                borderRadius: AppDimensions.borderRadiusSm,
                              ),
                            ),
                            const SizedBox(width: AppDimensions.spacingSm),
                            Container(
                              width: 50,
                              height: 12,
                              decoration: BoxDecoration(
                                color: AppColors.surfaceLight,
                                borderRadius: AppDimensions.borderRadiusSm,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Build loading indicator
  Widget _buildLoadingIndicator() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
          const SizedBox(height: AppDimensions.spacingMd),
          Text(
            _l10n.loadingProcessing,
            style: TextStyle(
              fontSize: AppDimensions.fontBodyMd,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  /// Build error state
  Widget _buildErrorState({
    required String message,
    required VoidCallback onRetry,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingXl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: AppDimensions.iconXxl,
              color: AppColors.error,
            ),
            const SizedBox(height: AppDimensions.spacingLg),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: AppDimensions.fontBodyLg,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppDimensions.spacingLg),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(_l10n.btnRetry),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.textWhite,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build empty state
  Widget _buildEmptyState({
    required IconData icon,
    required String message,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingXl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: AppDimensions.iconXxl,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: AppDimensions.spacingLg),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: AppDimensions.fontBodyLg,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Handle AI estimation
  Future<void> _handleAIEstimation() async {
    final description = _aiTextController.text.trim();

    if (description.isEmpty || description.length < 5) {
      _showSnackBar(_l10n.aiDescriptionMin, isError: true);
      return;
    }

    final success = await ref
        .read(aiEstimationControllerProvider.notifier)
        .estimateFood(description, l10n: _l10n);

    if (!success) {
      // Error is already shown in state, no need to show snackbar
    }
  }

  Future<void> _handleAIBulkAdd(List<Food> foods) async {
    if (_selectedAIMealType == null) {
      _showSnackBar(_l10n.selectMealType, isError: true);
      return;
    }

    final user = ref.read(currentUserProvider);
    if (user == null) {
      _showSnackBar(_l10n.loginRequired, isError: true);
      return;
    }

    if (foods.isEmpty) {
      _showSnackBar(_l10n.noFoodsToAdd, isError: true);
      return;
    }

    setState(() {
      _isBulkSubmitting = true;
    });

    try {
      final now = DateTime.now();
      final logs = foods
          .map(
            (food) => FoodLog(
              id: const Uuid().v4(),
              userId: user.id,
              foodName: food.name,
              calories: food.calories,
              protein: food.protein,
              carbs: food.carbs,
              fat: food.fat,
              servingSize: food.servingSize,
              mealType: _selectedAIMealType!,
              loggedAt: now,
              createdAt: now,
            ),
          )
          .toList();

      final controller = ref.read(foodLogControllerProvider.notifier);
      final success = await controller.addFoodLogs(logs, l10n: _l10n);

      if (!mounted) return;

      if (success) {
        _showSnackBar(_l10n.addFoodLogSuccess);
        context.pop();
      } else {
        final error = ref.read(foodLogControllerProvider).error;
        _showSnackBar(error ?? _l10n.addFoodLogFailed, isError: true);
      }
    } catch (e) {
      if (!mounted) return;
      _showSnackBar(_l10n.errorWithDetails(e.toString()), isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isBulkSubmitting = false;
        });
      }
    }
  }

  Future<void> _handleSearchBulkAdd(List<Food> foods) async {
    if (_selectedSearchMealType == null) {
      _showSnackBar(_l10n.selectMealType, isError: true);
      return;
    }

    final user = ref.read(currentUserProvider);
    if (user == null) {
      _showSnackBar(_l10n.loginRequired, isError: true);
      return;
    }

    if (foods.isEmpty) {
      _showSnackBar(_l10n.selectFoodFirst, isError: true);
      return;
    }

    setState(() {
      _isSearchBulkSubmitting = true;
    });

    try {
      final now = DateTime.now();
      final logs = foods
          .map(
            (food) => FoodLog(
              id: const Uuid().v4(),
              userId: user.id,
              foodName: food.name,
              calories: food.calories,
              protein: food.protein,
              carbs: food.carbs,
              fat: food.fat,
              servingSize: food.servingSize,
              mealType: _selectedSearchMealType!,
              loggedAt: now,
              createdAt: now,
            ),
          )
          .toList();

      final controller = ref.read(foodLogControllerProvider.notifier);
      final success = await controller.addFoodLogs(logs, l10n: _l10n);

      if (!mounted) return;

      if (success) {
        _showSnackBar(_l10n.addFoodLogSuccess);
        _clearSearchSelection();
        context.pop();
      } else {
        final error = ref.read(foodLogControllerProvider).error;
        _showSnackBar(error ?? _l10n.addFoodLogFailed, isError: true);
      }
    } catch (e) {
      if (!mounted) return;
      _showSnackBar(_l10n.errorWithDetails(e.toString()), isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isSearchBulkSubmitting = false;
        });
      }
    }
  }

  /// Handle manual save
  Future<void> _handleManualSave() async {
    final hasDrafts = _manualDraftFoods.isNotEmpty;
    final hasPendingInput = _nameController.text.trim().isNotEmpty ||
        _caloriesController.text.trim().isNotEmpty ||
        _proteinController.text.trim().isNotEmpty ||
        _carbsController.text.trim().isNotEmpty ||
        _fatController.text.trim().isNotEmpty;

    if (!hasDrafts) {
      // Validate form for single item
      if (!_manualFormKey.currentState!.validate()) {
        return;
      }
    } else if (hasPendingInput) {
      _showSnackBar(
        _l10n.draftInputPending,
        isError: true,
      );
      return;
    }

    // Validate meal type
    if (_selectedMealType == null) {
      _showSnackBar(_l10n.selectMealType, isError: true);
      return;
    }

    // Get user
    final user = ref.read(currentUserProvider);
    if (user == null) {
      _showSnackBar(_l10n.loginRequired, isError: true);
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final foods = <Food>[];
      if (hasDrafts) {
        foods.addAll(_manualDraftFoods);
      } else {
        // Parse values with defaults
        final calories = double.parse(_caloriesController.text.trim());
        final protein = _proteinController.text.trim().isEmpty
            ? 0.0
            : double.parse(_proteinController.text.trim());
        final carbs = _carbsController.text.trim().isEmpty
            ? 0.0
            : double.parse(_carbsController.text.trim());
        final fat = _fatController.text.trim().isEmpty
            ? 0.0
            : double.parse(_fatController.text.trim());

        foods.add(
          Food(
            id: const Uuid().v4(),
            name: _nameController.text.trim(),
            calories: calories,
            protein: protein,
            carbs: carbs,
            fat: fat,
            servingSize: _l10n.servingSizeSingle,
          ),
        );
      }

      final now = DateTime.now();
      final logs = foods
          .map(
            (food) => FoodLog(
              id: const Uuid().v4(),
              userId: user.id,
              foodName: food.name,
              calories: food.calories,
              protein: food.protein,
              carbs: food.carbs,
              fat: food.fat,
              servingSize: food.servingSize,
              mealType: _selectedMealType!,
              loggedAt: now,
              createdAt: now,
            ),
          )
          .toList();

      final controller = ref.read(foodLogControllerProvider.notifier);
      final success = await controller.addFoodLogs(logs, l10n: _l10n);

      if (!mounted) return;

      if (success) {
        _showSnackBar(_l10n.addFoodLogSuccess);
        context.pop();
      } else {
        final error = ref.read(foodLogControllerProvider).error;
        _showSnackBar(error ?? _l10n.addFoodLogFailed, isError: true);
      }
    } catch (e) {
      if (!mounted) return;
      _showSnackBar(_l10n.errorWithDetails(e.toString()), isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  /// Navigate to food detail screen
  void _navigateToFoodDetail(Food food) {
    context.push(RouteNames.getFoodDetailRoute(food.id), extra: food);
  }
}
