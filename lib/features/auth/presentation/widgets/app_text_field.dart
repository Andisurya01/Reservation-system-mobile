import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_dimensions.dart';

/// AppTextField — reusable input field dengan built-in validation state
/// Bisa dipakai di seluruh fitur, bukan hanya auth
class AppTextField extends StatefulWidget {
  final String label;
  final String? hint;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final bool obscureText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool enabled;
  final int? maxLines;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final void Function(String)? onChanged;
  final void Function(String)? onSubmitted;
  final void Function()? onTap;
  final FocusNode? focusNode;
  final bool autofocus;
  final String? errorText; // error dari luar (server error)

  const AppTextField({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.obscureText = false,
    this.prefixIcon,
    this.suffixIcon,
    this.enabled = true,
    this.maxLines = 1,
    this.maxLength,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.focusNode,
    this.autofocus = false,
    this.errorText,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  String? _validationError;
  bool _hasInteracted = false;

  void _onChanged(String value) {
    if (_hasInteracted && widget.validator != null) {
      setState(() {
        _validationError = widget.validator!(value);
      });
    }
    widget.onChanged?.call(value);
  }

  void _onBlur() {
    if (!_hasInteracted) {
      setState(() => _hasInteracted = true);
    }
    if (widget.validator != null) {
      setState(() {
        _validationError = widget.validator!(widget.controller?.text ?? '');
      });
    }
  }

  String? get _effectiveError => widget.errorText ?? _validationError;
  bool get _hasError => _effectiveError != null;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label
        Text(widget.label, style: AppTextStyles.labelMedium),
        const SizedBox(height: 6),

        // Input field
        Focus(
          onFocusChange: (hasFocus) {
            if (!hasFocus) _onBlur();
          },
          child: TextFormField(
            controller: widget.controller,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            obscureText: widget.obscureText,
            enabled: widget.enabled,
            maxLines: widget.maxLines,
            maxLength: widget.maxLength,
            inputFormatters: widget.inputFormatters,
            autofocus: widget.autofocus,
            focusNode: widget.focusNode,
            onChanged: _onChanged,
            onFieldSubmitted: widget.onSubmitted,
            onTap: widget.onTap,
            style: AppTextStyles.bodyLarge.copyWith(
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: widget.hint,
              prefixIcon: widget.prefixIcon,
              suffixIcon: widget.suffixIcon,
              // Override border color saat error
              enabledBorder: _hasError
                  ? OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      borderSide: const BorderSide(color: AppColors.borderError),
                    )
                  : null,
              focusedBorder: _hasError
                  ? OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      borderSide: const BorderSide(
                          color: AppColors.borderError, width: 1.5),
                    )
                  : null,
              // Sembunyikan error text bawaan Material — kita render sendiri
              errorText: null,
              errorStyle: const TextStyle(height: 0),
              counterText: '',
            ),
          ),
        ),

        // Error message — custom render untuk kontrol penuh
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          child: _hasError
              ? Padding(
                  padding: const EdgeInsets.only(top: 4, left: 4),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 12,
                        color: AppColors.error,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          _effectiveError!,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

/// AppPasswordField — TextField khusus password dengan toggle visibility
class AppPasswordField extends StatefulWidget {
  final String label;
  final String? hint;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final TextInputAction textInputAction;
  final void Function(String)? onChanged;
  final void Function(String)? onSubmitted;
  final FocusNode? focusNode;
  final bool showStrengthIndicator;
  final String? errorText;

  const AppPasswordField({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.validator,
    this.textInputAction = TextInputAction.done,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.showStrengthIndicator = false,
    this.errorText,
  });

  @override
  State<AppPasswordField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends State<AppPasswordField> {
  bool _obscure = true;
  PasswordStrength _strength = PasswordStrength.empty;

  void _onChanged(String value) {
    if (widget.showStrengthIndicator) {
      setState(() => _strength = _calculateStrength(value));
    }
    widget.onChanged?.call(value);
  }

  PasswordStrength _calculateStrength(String password) {
    if (password.isEmpty) return PasswordStrength.empty;

    int score = 0;
    if (password.length >= 8) score++;
    if (password.contains(RegExp(r'[A-Z]'))) score++;
    if (password.contains(RegExp(r'[0-9]'))) score++;
    if (password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) score++;

    if (score <= 1) return PasswordStrength.weak;
    if (score == 2) return PasswordStrength.medium;
    return PasswordStrength.strong;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppTextField(
          label: widget.label,
          hint: widget.hint ?? '••••••••',
          controller: widget.controller,
          validator: widget.validator,
          obscureText: _obscure,
          textInputAction: widget.textInputAction,
          onChanged: _onChanged,
          onSubmitted: widget.onSubmitted,
          focusNode: widget.focusNode,
          errorText: widget.errorText,
          suffixIcon: IconButton(
            icon: Icon(
              _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
              size: AppDimensions.iconSize,
              color: AppColors.iconSecondary,
            ),
            onPressed: () => setState(() => _obscure = !_obscure),
          ),
        ),

        // Password strength indicator
        if (widget.showStrengthIndicator && _strength != PasswordStrength.empty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: _PasswordStrengthIndicator(strength: _strength),
          ),
      ],
    );
  }
}

enum PasswordStrength { empty, weak, medium, strong }

class _PasswordStrengthIndicator extends StatelessWidget {
  final PasswordStrength strength;

  const _PasswordStrengthIndicator({required this.strength});

  Color get _color => switch (strength) {
    PasswordStrength.weak   => AppColors.strengthWeak,
    PasswordStrength.medium => AppColors.strengthMedium,
    PasswordStrength.strong => AppColors.strengthStrong,
    _                       => AppColors.border,
  };

  String get _label => switch (strength) {
    PasswordStrength.weak   => 'Lemah. Tambahkan simbol untuk keamanan lebih.',
    PasswordStrength.medium => 'Sedang. Tambahkan simbol untuk keamanan lebih.',
    PasswordStrength.strong => 'Kuat. Password sangat aman.',
    _                       => '',
  };

  int get _filledBars => switch (strength) {
    PasswordStrength.weak   => 1,
    PasswordStrength.medium => 2,
    PasswordStrength.strong => 3,
    _                       => 0,
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Bar indicators
        Row(
          children: List.generate(3, (i) {
            return Expanded(
              child: Container(
                height: 4,
                margin: EdgeInsets.only(right: i < 2 ? 4 : 0),
                decoration: BoxDecoration(
                  color: i < _filledBars ? _color : AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 4),
        Text(_label, style: AppTextStyles.caption),
      ],
    );
  }
}