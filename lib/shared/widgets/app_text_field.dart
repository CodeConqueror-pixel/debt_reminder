import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Standardized RTL-aware form input built on [TextFormField].
class AppTextField extends StatelessWidget {
  /// Creates an [AppTextField].
  const AppTextField({
    super.key,
    this.controller,
    this.initialValue,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.prefixIcon,
    this.suffixIcon,
    this.keyboardType,
    this.textInputAction,
    this.textDirection,
    this.enabled = true,
    this.readOnly = false,
    this.maxLines = 1,
    this.inputFormatters,
    this.validator,
    this.onChanged,
  });

  /// Controller for the text field.
  final TextEditingController? controller;

  /// Optional initial text when [controller] is omitted.
  final String? initialValue;

  /// Localized field label.
  final String? labelText;

  /// Localized hint text.
  final String? hintText;

  /// Optional helper text shown beneath the field.
  final String? helperText;

  /// Optional explicit error message.
  final String? errorText;

  /// Optional leading icon widget.
  final Widget? prefixIcon;

  /// Optional trailing icon widget.
  final Widget? suffixIcon;

  /// Keyboard input type.
  final TextInputType? keyboardType;

  /// Keyboard action button.
  final TextInputAction? textInputAction;

  /// Optional explicit direction (e.g., [TextDirection.ltr] for phones/amounts).
  final TextDirection? textDirection;

  /// Whether the field accepts user interaction.
  final bool enabled;

  /// Whether the field is read-only.
  final bool readOnly;

  /// Maximum lines for the field.
  final int maxLines;

  /// Optional input formatters.
  final List<TextInputFormatter>? inputFormatters;

  /// Optional form validator callback.
  final String? Function(String?)? validator;

  /// Callback invoked when the text changes.
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      initialValue: initialValue,
      enabled: enabled,
      readOnly: readOnly,
      maxLines: maxLines,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textDirection: textDirection,
      inputFormatters: inputFormatters,
      validator: validator,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        helperText: helperText,
        errorText: errorText,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
      ),
    );
  }
}
