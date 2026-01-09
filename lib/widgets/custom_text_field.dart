import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:platemate/l10n/app_localizations.dart';
import '../constants/constants.dart';

/// Styled text input field consistent with app theme
/// 
/// Supports validation, password visibility toggle, icons, and error states.
/// Automatically handles keyboard types and input actions.
class CustomTextField extends StatefulWidget {
  /// Label text displayed above the field
  final String? label;
  
  /// Placeholder hint text
  final String? hint;
  
  /// Text editing controller
  final TextEditingController? controller;
  
  /// Validator function for form validation
  final String? Function(String?)? validator;
  
  /// Whether to obscure text (for passwords)
  final bool obscureText;
  
  /// Keyboard type for input
  final TextInputType keyboardType;
  
  /// Text input action button
  final TextInputAction textInputAction;
  
  /// Optional leading icon
  final IconData? prefixIcon;
  
  /// Optional trailing icon
  final IconData? suffixIcon;
  
  /// Callback when suffix icon is pressed
  final VoidCallback? onSuffixIconPressed;
  
  /// Maximum number of lines (null for single line)
  final int? maxLines;
  
  /// Minimum number of lines
  final int minLines;
  
  /// Whether the field is enabled
  final bool enabled;
  
  /// Initial value for the field
  final String? initialValue;
  
  /// Callback when text changes
  final void Function(String)? onChanged;
  
  /// Callback when field is submitted
  final void Function(String)? onFieldSubmitted;
  
  /// List of input formatters
  final List<TextInputFormatter>? inputFormatters;

  const CustomTextField({
    super.key,
    this.label,
    this.hint,
    this.controller,
    this.validator,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.done,
    this.prefixIcon,
    this.suffixIcon,
    this.onSuffixIconPressed,
    this.maxLines = 1,
    this.minLines = 1,
    this.enabled = true,
    this.initialValue,
    this.onChanged,
    this.onFieldSubmitted,
    this.inputFormatters,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  late bool _obscureText;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.obscureText;
  }

  void _togglePasswordVisibility() {
    setState(() {
      _obscureText = !_obscureText;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Determine if we should show password toggle
    final bool isPasswordField = widget.obscureText;
    final bool hasCustomSuffixIcon = widget.suffixIcon != null;

    Widget? suffixIconWidget;
    
    if (isPasswordField) {
      // Password field with visibility toggle
      suffixIconWidget = IconButton(
        icon: Icon(
          _obscureText ? Icons.visibility_off : Icons.visibility,
          color: AppColors.textSecondary,
          size: AppDimensions.iconSm,
        ),
        onPressed: _togglePasswordVisibility,
        tooltip: _obscureText
            ? l10n.tooltipShowPassword
            : l10n.tooltipHidePassword,
      );
    } else if (hasCustomSuffixIcon) {
      // Custom suffix icon
      suffixIconWidget = IconButton(
        icon: Icon(
          widget.suffixIcon,
          color: AppColors.textSecondary,
          size: AppDimensions.iconSm,
        ),
        onPressed: widget.onSuffixIconPressed,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: const TextStyle(
              fontSize: AppDimensions.fontBodyMd,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppDimensions.spacingSm),
        ],
        TextFormField(
          controller: widget.controller,
          initialValue: widget.initialValue,
          validator: widget.validator,
          obscureText: isPasswordField ? _obscureText : false,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          maxLines: widget.maxLines,
          minLines: widget.minLines,
          enabled: widget.enabled,
          onChanged: widget.onChanged,
          onFieldSubmitted: widget.onFieldSubmitted,
          inputFormatters: widget.inputFormatters,
          style: const TextStyle(
            fontSize: AppDimensions.fontBodyMd,
            color: AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: const TextStyle(
              color: AppColors.textHint,
              fontSize: AppDimensions.fontBodyMd,
            ),
            prefixIcon: widget.prefixIcon != null
                ? Icon(
                    widget.prefixIcon,
                    color: AppColors.textSecondary,
                    size: AppDimensions.iconMd,
                  )
                : null,
            suffixIcon: suffixIconWidget,
            filled: true,
            fillColor: widget.enabled 
                ? AppColors.surfaceLight 
                : AppColors.backgroundLight,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spacingMd,
              vertical: AppDimensions.spacingMd,
            ),
            border: OutlineInputBorder(
              borderRadius: AppDimensions.borderRadiusMd,
              borderSide: const BorderSide(
                color: AppColors.divider,
                width: 1.0,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: AppDimensions.borderRadiusMd,
              borderSide: const BorderSide(
                color: AppColors.divider,
                width: 1.0,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: AppDimensions.borderRadiusMd,
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 2.0,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: AppDimensions.borderRadiusMd,
              borderSide: const BorderSide(
                color: AppColors.error,
                width: 1.0,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: AppDimensions.borderRadiusMd,
              borderSide: const BorderSide(
                color: AppColors.error,
                width: 2.0,
              ),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: AppDimensions.borderRadiusMd,
              borderSide: const BorderSide(
                color: AppColors.divider,
                width: 1.0,
              ),
            ),
            errorStyle: const TextStyle(
              color: AppColors.error,
              fontSize: AppDimensions.fontCaption,
            ),
          ),
        ),
      ],
    );
  }
}
