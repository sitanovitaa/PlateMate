import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:platemate/l10n/app_localizations.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_dimensions.dart';
import '../../providers/auth_provider.dart';
import '../../router/route_names.dart';
import '../../utils/validators.dart';

/// Register Screen for PlateMate
/// 
/// Provides user registration with email, password, and confirm password.
/// Features:
/// - Email, password, and confirm password input fields with validation
/// - Password visibility toggle for both password fields
/// - Password matching validation
/// - Loading state during registration
/// - Error handling with user feedback
/// - Navigation to login screen
/// - Auto-redirect to onboarding on successful registration
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  // Form key for validation
  final _formKey = GlobalKey<FormState>();
  
  // Text editing controllers
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  // Focus nodes for field navigation
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  final _confirmPasswordFocusNode = FocusNode();
  
  // Password visibility state
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  AppLocalizations get _l10n => AppLocalizations.of(context)!;

  @override
  void dispose() {
    // Clean up controllers and focus nodes
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();
    super.dispose();
  }

  /// Validate that confirm password matches password
  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return _l10n.errorConfirmPasswordRequired;
    }
    
    if (value != _passwordController.text) {
      return _l10n.errorPasswordMismatch;
    }
    
    return null;
  }

  /// Handle register form submission
  Future<void> _handleRegister() async {
    // Dismiss keyboard
    FocusScope.of(context).unfocus();

    // Validate form
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Get auth controller
    final authController = ref.read(authControllerProvider.notifier);

    // Attempt sign up
    final success = await authController.signUp(
      _emailController.text.trim(),
      _passwordController.text,
      l10n: _l10n,
    );

    // Handle result
    if (!mounted) return;

    if (success) {
      // Success - show success message and navigate to onboarding
      if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_l10n.successSignUp),
              backgroundColor: AppColors.success,
              duration: const Duration(seconds: 2),
            ),
          );
        
        // Navigate to onboarding
        context.go(RouteNames.onboarding);
      }
    } else {
      // Show error message
      final error = ref.read(authControllerProvider).error;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error ?? _l10n.errorAuth),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  /// Navigate to login screen
  void _navigateToLogin() {
    context.go(RouteNames.login);
  }

  @override
  Widget build(BuildContext context) {
    // Watch auth controller state for loading and error
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.isLoading;
    final screenHeight = MediaQuery.of(context).size.height;
    final isShort = screenHeight < 720;
    final viewInsets = MediaQuery.of(context).viewInsets.bottom;
    final isKeyboardOpen = viewInsets > 0;
    final logoScale = isKeyboardOpen ? 0.22 : 0.3;
    final logoSize = (screenHeight * logoScale).clamp(150.0, 240.0);
    final topSpacing = isKeyboardOpen
        ? AppDimensions.spacingSm
        : (isShort ? AppDimensions.spacingMd : AppDimensions.spacingLg);
    final sectionSpacing = isKeyboardOpen
        ? AppDimensions.spacingMd
        : (isShort ? AppDimensions.spacingLg : AppDimensions.spacingXl);
    final fieldSpacing = isKeyboardOpen
        ? AppDimensions.spacingSm
        : (isShort ? AppDimensions.spacingMd : AppDimensions.spacingLg);
    final bottomSpacing = isKeyboardOpen
        ? AppDimensions.spacingSm
        : (isShort ? AppDimensions.spacingMd : AppDimensions.spacingLg);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppColors.backgroundDeepGreen,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: AppColors.authBackgroundGradient,
        ),
        child: SafeArea(
          child: AnimatedPadding(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            padding: EdgeInsets.only(bottom: viewInsets),
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: AppDimensions.screenPadding,
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Top spacing
                    SizedBox(height: topSpacing),

                    // Logo/Icon section
                    _buildLogoSection(
                      logoSize: logoSize,
                      showSubtitle: !isKeyboardOpen,
                    ),

                    // Spacing
                    SizedBox(height: sectionSpacing),

                    // Email field
                    _buildEmailField(),

                    // Spacing
                    SizedBox(height: fieldSpacing),

                    // Password field
                    _buildPasswordField(),

                    // Spacing
                    SizedBox(height: fieldSpacing),

                    // Confirm Password field
                    _buildConfirmPasswordField(),

                    // Spacing
                    SizedBox(height: fieldSpacing),

                    // Register button
                    _buildRegisterButton(isLoading),

                    // Spacing
                    SizedBox(height: fieldSpacing),

                    // Login link
                    _buildLoginLink(),

                    // Bottom spacing
                    SizedBox(height: bottomSpacing),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Build logo and header section
  Widget _buildLogoSection({
    required double logoSize,
    required bool showSubtitle,
  }) {
    return Column(
      children: [
        Image.asset(
          'assets/splash/splash_icon.png',
          width: logoSize,
          height: logoSize,
          fit: BoxFit.contain,
        ),

        const SizedBox(height: AppDimensions.spacingLg),

        // Page title
        Text(
          _l10n.registerTitle,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textWhite,
                fontSize: AppDimensions.fontH3,
              ),
        ),

        if (showSubtitle) ...[
          const SizedBox(height: AppDimensions.spacingSm),
          Text(
            _l10n.registerSubtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textWhite.withValues(alpha: 0.9),
                  fontSize: AppDimensions.fontBodyMd,
                ),
          ),
        ],
      ],
    );
  }

  /// Build email input field
  Widget _buildEmailField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _l10n.labelEmail,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textWhite,
              ),
        ),
        const SizedBox(height: AppDimensions.spacingSm),
        TextFormField(
          controller: _emailController,
          focusNode: _emailFocusNode,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          enabled: !ref.watch(authControllerProvider).isLoading,
          onFieldSubmitted: (_) {
            // Move focus to password field
            _passwordFocusNode.requestFocus();
          },
          decoration: InputDecoration(
            hintText: _l10n.emailHint,
            prefixIcon: const Icon(Icons.email_outlined),
            filled: true,
            fillColor: AppColors.surfaceLight,
            border: OutlineInputBorder(
              borderRadius: AppDimensions.borderRadiusLg,
              borderSide: const BorderSide(color: AppColors.divider),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: AppDimensions.borderRadiusLg,
              borderSide: const BorderSide(color: AppColors.divider),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: AppDimensions.borderRadiusLg,
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: AppDimensions.borderRadiusLg,
              borderSide: const BorderSide(color: AppColors.error),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: AppDimensions.borderRadiusLg,
              borderSide: const BorderSide(color: AppColors.error, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spacingMd,
              vertical: AppDimensions.spacingMd,
            ),
          ),
          validator: (value) => Validators.validateEmail(_l10n, value),
        ),
      ],
    );
  }

  /// Build password input field with visibility toggle
  Widget _buildPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _l10n.labelPassword,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textWhite,
              ),
        ),
        const SizedBox(height: AppDimensions.spacingSm),
        TextFormField(
          controller: _passwordController,
          focusNode: _passwordFocusNode,
          obscureText: _obscurePassword,
          textInputAction: TextInputAction.next,
          enabled: !ref.watch(authControllerProvider).isLoading,
          onFieldSubmitted: (_) {
            // Move focus to confirm password field
            _confirmPasswordFocusNode.requestFocus();
          },
          decoration: InputDecoration(
            hintText: _l10n.passwordHint,
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_off : Icons.visibility,
              ),
              onPressed: () {
                setState(() {
                  _obscurePassword = !_obscurePassword;
                });
              },
            ),
            filled: true,
            fillColor: AppColors.surfaceLight,
            border: OutlineInputBorder(
              borderRadius: AppDimensions.borderRadiusLg,
              borderSide: const BorderSide(color: AppColors.divider),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: AppDimensions.borderRadiusLg,
              borderSide: const BorderSide(color: AppColors.divider),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: AppDimensions.borderRadiusLg,
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: AppDimensions.borderRadiusLg,
              borderSide: const BorderSide(color: AppColors.error),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: AppDimensions.borderRadiusLg,
              borderSide: const BorderSide(color: AppColors.error, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spacingMd,
              vertical: AppDimensions.spacingMd,
            ),
          ),
          validator: (value) => Validators.validatePassword(_l10n, value),
        ),
      ],
    );
  }

  /// Build confirm password input field with visibility toggle
  Widget _buildConfirmPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _l10n.labelConfirmPassword,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textWhite,
              ),
        ),
        const SizedBox(height: AppDimensions.spacingSm),
        TextFormField(
          controller: _confirmPasswordController,
          focusNode: _confirmPasswordFocusNode,
          obscureText: _obscureConfirmPassword,
          textInputAction: TextInputAction.done,
          enabled: !ref.watch(authControllerProvider).isLoading,
          onFieldSubmitted: (_) {
            // Submit form on done
            _handleRegister();
          },
          decoration: InputDecoration(
            hintText: _l10n.confirmPasswordHint,
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              icon: Icon(
                _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
              ),
              onPressed: () {
                setState(() {
                  _obscureConfirmPassword = !_obscureConfirmPassword;
                });
              },
            ),
            filled: true,
            fillColor: AppColors.surfaceLight,
            border: OutlineInputBorder(
              borderRadius: AppDimensions.borderRadiusLg,
              borderSide: const BorderSide(color: AppColors.divider),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: AppDimensions.borderRadiusLg,
              borderSide: const BorderSide(color: AppColors.divider),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: AppDimensions.borderRadiusLg,
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: AppDimensions.borderRadiusLg,
              borderSide: const BorderSide(color: AppColors.error),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: AppDimensions.borderRadiusLg,
              borderSide: const BorderSide(color: AppColors.error, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spacingMd,
              vertical: AppDimensions.spacingMd,
            ),
          ),
          validator: _validateConfirmPassword,
        ),
      ],
    );
  }

  /// Build register button with loading state
  Widget _buildRegisterButton(bool isLoading) {
    return SizedBox(
      height: AppDimensions.buttonHeightLg,
      child: ElevatedButton(
        onPressed: isLoading ? null : _handleRegister,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textWhite,
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.6),
          disabledForegroundColor: AppColors.textWhite.withValues(alpha: 0.7),
          shape: RoundedRectangleBorder(
            borderRadius: AppDimensions.borderRadiusLg,
          ),
          elevation: 2,
        ),
        child: isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.textWhite),
                ),
              )
            : Text(
                _l10n.btnSignUp,
                style: const TextStyle(
                  fontSize: AppDimensions.fontBodyLg,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }

  /// Build login link
  Widget _buildLoginLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '${_l10n.registerHaveAccount} ',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textWhite.withValues(alpha: 0.85),
              ),
        ),
        TextButton(
          onPressed: ref.watch(authControllerProvider).isLoading
              ? null
              : _navigateToLogin,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spacingSm,
              vertical: AppDimensions.spacingXs,
            ),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            _l10n.btnLogin,
            style: TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
              fontSize: AppDimensions.fontBodyMd,
            ),
          ),
        ),
      ],
    );
  }
}
