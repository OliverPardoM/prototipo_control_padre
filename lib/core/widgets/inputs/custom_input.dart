import 'package:control_parental/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppInput extends StatefulWidget {
  final String? label;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final Widget? prefix;
  final Widget? suffix;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final FormFieldValidator<String>? validator;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;
  final TextAlign textAlign;
  final AutovalidateMode? autovalidateMode;
  final EdgeInsetsGeometry? contentPadding;
  final double? height;
  final Color? fillColor;
  final Color? borderColor;
  final Color? focusedBorderColor;
  final Color? errorBorderColor;
  final double? borderRadius;
  final bool showCursor;
  final VoidCallback? onEditingComplete;
  final bool expands;
  final ScrollController? scrollController;
  final String? initialValue;
  final bool? enableSuggestions;
  final bool? enableIMEPersonalizedLearning;
  final bool autocorrect;

  const AppInput({
    super.key,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.prefixIcon,
    this.suffixIcon,
    this.prefix,
    this.suffix,
    this.controller,
    this.focusNode,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.validator,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    this.textAlign = TextAlign.start,
    this.autovalidateMode,
    this.contentPadding,
    this.height,
    this.fillColor,
    this.borderColor,
    this.focusedBorderColor,
    this.errorBorderColor,
    this.borderRadius,
    this.showCursor = true,
    this.onEditingComplete,
    this.expands = false,
    this.scrollController,
    this.initialValue,
    this.enableSuggestions,
    this.enableIMEPersonalizedLearning,
    this.autocorrect = true,
  });

  @override
  State<AppInput> createState() => _AppInputState();
}

class _AppInputState extends State<AppInput> {
  late TextEditingController _controller;
  late FocusNode _focusNode;
  bool _hasError = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    if (widget.initialValue != null) {
      _controller.text = widget.initialValue!;
    }
    _focusNode = widget.focusNode ?? FocusNode();
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    if (widget.focusNode == null) {
      _focusNode.dispose();
    }
    super.dispose();
  }

  void _validate() {
    if (widget.validator != null) {
      final result = widget.validator!(_controller.text);
      setState(() {
        _hasError = result != null;
        _errorText = result;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customColors = theme.extension<CustomColors>()!;

    final isDark = theme.brightness == Brightness.dark;
    final isEnabled = widget.enabled && !widget.readOnly;

    final defaultFillColor =
        widget.fillColor ??
        (isDark ? customColors.input.withOpacity(0.15) : Colors.grey.shade50);

    final defaultBorderColor =
        widget.borderColor ??
        (widget.errorText != null || _hasError
            ? (widget.errorBorderColor ?? theme.colorScheme.error)
            : customColors.border);

    final defaultFocusedBorderColor =
        widget.focusedBorderColor ?? theme.colorScheme.primary;

    final defaultTextColor = theme.colorScheme.onSurface;
    final defaultHintColor = customColors.foreground.withOpacity(0.6);
    final defaultLabelColor = customColors.foreground;

    final double? defaultHeight =
        widget.height ?? (widget.maxLines == 1 ? 36 : null); // h-9 = 36px

    final double defaultBorderRadius =
        widget.borderRadius ?? (AppTheme.baseRadius - 2); // 8px (rounded-md)

    final defaultContentPadding =
        widget.contentPadding ??
        const EdgeInsets.symmetric(horizontal: 8, vertical: 12); // px-3 py-1

    final baseTextStyle = theme.textTheme.bodyLarge?.copyWith(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      color: defaultTextColor,
    );

    final hintStyle = theme.textTheme.bodyLarge?.copyWith(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      color: defaultHintColor,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              widget.label!,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: widget.errorText != null || _hasError
                    ? theme.colorScheme.error
                    : defaultLabelColor,
              ),
            ),
          ),
        ],

        TextFormField(
          controller: _controller,
          validator: widget.validator,
          focusNode: _focusNode,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          obscureText: widget.obscureText,
          enabled: isEnabled,
          readOnly: widget.readOnly,
          autofocus: widget.autofocus,
          maxLines: widget.expands ? null : widget.maxLines,
          minLines: widget.expands ? null : widget.minLines,
          maxLength: widget.maxLength,
          onChanged: (value) {
            widget.onChanged?.call(value);
          },
          onFieldSubmitted: widget.onSubmitted,
          onTap: widget.onTap,
          onEditingComplete: widget.onEditingComplete,
          inputFormatters: widget.inputFormatters,
          textCapitalization: widget.textCapitalization,
          textAlign: widget.textAlign,
          autovalidateMode: widget.autovalidateMode,
          showCursor: widget.showCursor,
          expands: widget.expands,
          scrollController: widget.scrollController,
          enableSuggestions: widget.enableSuggestions ?? true,
          enableIMEPersonalizedLearning:
              widget.enableIMEPersonalizedLearning ?? true,
          autocorrect: widget.autocorrect,
          style: baseTextStyle,
          decoration: InputDecoration(
            isDense: true,
            contentPadding: defaultContentPadding,

            hintText: widget.hintText,
            hintStyle: hintStyle,

            helperText: !_hasError && widget.errorText == null
                ? widget.helperText
                : null,
            helperStyle: theme.textTheme.bodySmall?.copyWith(
              color: customColors.foreground.withOpacity(0.6),
              fontSize: 12,
            ),

            errorText: widget.errorText ?? _errorText,
            errorStyle: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            errorMaxLines: 3,

            prefixIcon: widget.prefixIcon != null
                ? Padding(
                    padding: const EdgeInsets.only(right: 0),
                    child: widget.prefixIcon,
                  )
                : null,
            prefix: widget.prefix,
            prefixIconConstraints: const BoxConstraints(
              minWidth: 32,
              minHeight: 32,
            ),

            suffixIcon: widget.suffixIcon != null
                ? Padding(
                    padding: const EdgeInsets.only(left: 0),
                    child: widget.suffixIcon,
                  )
                : null,
            suffix: widget.suffix,
            suffixIconConstraints: const BoxConstraints(
              minWidth: 32,
              minHeight: 32,
            ),

            counterText: widget.maxLength != null ? null : '',
            counterStyle: theme.textTheme.bodySmall?.copyWith(
              color: customColors.foreground.withOpacity(0.6),
              fontSize: 12,
            ),

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(defaultBorderRadius),
              borderSide: BorderSide(color: defaultBorderColor, width: 1),
            ),

            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(defaultBorderRadius),
              borderSide: BorderSide(color: defaultBorderColor, width: 1),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(defaultBorderRadius),
              borderSide: BorderSide(
                color: defaultFocusedBorderColor,
                width: 1.5,
              ),
            ),

            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(defaultBorderRadius),
              borderSide: BorderSide(color: theme.colorScheme.error, width: 1),
            ),

            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(defaultBorderRadius),
              borderSide: BorderSide(
                color: theme.colorScheme.error,
                width: 1.5,
              ),
            ),

            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(defaultBorderRadius),
              borderSide: BorderSide(
                color: defaultBorderColor.withOpacity(0.5),
                width: 1,
              ),
            ),

            // Fill
            filled: true,
            fillColor: isEnabled
                ? defaultFillColor
                : defaultFillColor.withOpacity(0.5),

            // Align
            alignLabelWithHint: true,
          ),
        ),

        if (widget.helperText != null &&
            widget.errorText == null &&
            !_hasError) ...[
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              widget.helperText!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: customColors.foreground.withOpacity(0.6),
                fontSize: 12,
              ),
            ),
          ),
        ],

        if (widget.maxLength != null) ...[
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  '${_controller.text.length}/${widget.maxLength}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: _controller.text.length > widget.maxLength!
                        ? theme.colorScheme.error
                        : customColors.foreground.withOpacity(0.6),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class AppFilledInput extends StatelessWidget {
  final String? label;
  final String? hintText;
  final String? errorText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final int? maxLines;
  final int? maxLength;
  final bool enabled;

  const AppFilledInput({
    super.key,
    this.label,
    this.hintText,
    this.errorText,
    this.controller,
    this.onChanged,
    this.obscureText = false,
    this.keyboardType,
    this.prefixIcon,
    this.suffixIcon,
    this.maxLines = 1,
    this.maxLength,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      onChanged: onChanged,
      obscureText: obscureText,
      keyboardType: keyboardType,
      maxLines: maxLines,
      maxLength: maxLength,
      enabled: enabled,
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        errorText: errorText,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        filled: true,
        fillColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.grey.shade800
            : Colors.grey.shade100,
      ),
    );
  }
}

class AppSearchInput extends StatelessWidget {
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;
  final String hintText;
  final bool autofocus;

  const AppSearchInput({
    super.key,
    this.controller,
    this.onChanged,
    this.onClear,
    this.hintText = 'Buscar...',
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppInput(
      controller: controller,
      onChanged: onChanged,
      hintText: hintText,
      autofocus: autofocus,

      borderRadius: 30,
      prefixIcon: const Icon(Icons.search, size: 20, color: Colors.grey),
      suffixIcon: onClear != null
          ? IconButton(
              icon: const Icon(Icons.close, size: 18, color: Colors.grey),
              onPressed: onClear,
            )
          : null,
      keyboardType: TextInputType.text,
      textInputAction: TextInputAction.search,
      onSubmitted: onChanged,
    );
  }
}
