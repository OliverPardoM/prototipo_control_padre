import 'package:control_parental/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
// Ajusta la ruta

enum AppButtonVariant {
  defaultStyle,
  destructive,
  outline,
  secondary,
  ghost,
  link,
}

enum AppButtonSize { xs, sm, md, lg, icon }

class AppButton extends StatelessWidget {
  final String? text;
  final Widget? child;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final bool expanded;

  const AppButton({
    super.key,
    this.text,
    this.child,
    required this.onPressed,
    this.variant = AppButtonVariant.defaultStyle,
    this.size = AppButtonSize.md,
    this.expanded = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customColors = theme.extension<CustomColors>()!;

    Widget button = _buildButton(theme, customColors, context);

    if (expanded) {
      button = SizedBox(width: double.infinity, child: button);
    }

    return button;
  }

  Widget _buildButton(
    ThemeData theme,
    CustomColors customColors,
    BuildContext context,
  ) {
    final style = _getStyle(theme, customColors, context);

    switch (variant) {
      case AppButtonVariant.outline:
        return OutlinedButton(
          style: style,
          onPressed: onPressed,
          child: _buildChild(context),
        );

      case AppButtonVariant.ghost:
      case AppButtonVariant.link:
        return TextButton(
          style: style,
          onPressed: onPressed,
          child: _buildChild(context),
        );

      default:
        return FilledButton(
          style: style,
          onPressed: onPressed,
          child: _buildChild(context),
        );
    }
  }

  Widget _buildChild(BuildContext context) {
    if (child != null) return child!;

    return Text(text ?? "", style: _getTextStyle(context));
  }

  TextStyle? _getTextStyle(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    switch (size) {
      case AppButtonSize.xs:
        return textTheme.labelLarge;

      case AppButtonSize.sm:
        return textTheme.bodyMedium;

      case AppButtonSize.md:
        return textTheme.bodyLarge;

      case AppButtonSize.lg:
        return textTheme.titleLarge;

      case AppButtonSize.icon:
        return null;
    }
  }

  ButtonStyle _getStyle(
    ThemeData theme,
    CustomColors customColors,
    BuildContext context,
  ) {
    Color? background;
    Color? foreground;
    Color? disabledBackground;
    Color? disabledForeground;
    Color? overlayColor;

    switch (variant) {
      case AppButtonVariant.defaultStyle:
        background = theme.colorScheme.primary;
        foreground = theme.colorScheme.onPrimary;
        disabledBackground = theme.colorScheme.primary.withOpacity(0.12);
        disabledForeground = theme.colorScheme.onSurface.withOpacity(0.38);
        overlayColor = theme.colorScheme.onPrimary.withOpacity(0.12);
        break;

      case AppButtonVariant.destructive:
        background = theme.colorScheme.error;
        foreground = theme.colorScheme.onError;
        disabledBackground = theme.colorScheme.error.withOpacity(0.12);
        disabledForeground = theme.colorScheme.onSurface.withOpacity(0.38);
        overlayColor = theme.colorScheme.onError.withOpacity(0.12);
        break;

      case AppButtonVariant.secondary:
        background = theme.colorScheme.secondary;
        foreground = theme.colorScheme.onSecondary;
        disabledBackground = theme.colorScheme.secondary.withOpacity(0.12);
        disabledForeground = theme.colorScheme.onSurface.withOpacity(0.38);
        overlayColor = theme.colorScheme.onSecondary.withOpacity(0.12);
        break;

      case AppButtonVariant.outline:
        background = Colors.transparent;
        foreground = theme.colorScheme.primary;
        disabledForeground = theme.colorScheme.onSurface.withOpacity(0.38);
        overlayColor = theme.colorScheme.primary.withOpacity(0.12);
        break;

      case AppButtonVariant.ghost:
        background = Colors.transparent;
        foreground = customColors.foreground;
        disabledForeground = theme.colorScheme.onSurface.withOpacity(0.38);
        overlayColor = customColors.foreground.withOpacity(0.12);
        break;

      case AppButtonVariant.link:
        background = Colors.transparent;
        foreground = theme.colorScheme.primary;
        disabledForeground = theme.colorScheme.onSurface.withOpacity(0.38);
        overlayColor = Colors.transparent; // Sin overlay para link
        break;
    }

    EdgeInsets padding;
    double height;
    double? minWidth;

    switch (size) {
      case AppButtonSize.xs:
        padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 4);
        height = 30;
        minWidth = 60;
        break;

      case AppButtonSize.sm:
        padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 6);
        height = 36;
        minWidth = 64;
        break;

      case AppButtonSize.md:
        padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 8);
        height = 44;
        minWidth = 72;
        break;

      case AppButtonSize.lg:
        padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 12);
        height = 52;
        minWidth = 80;
        break;

      case AppButtonSize.icon:
        padding = EdgeInsets.zero;
        height = 44;
        minWidth = 44;
        break;
    }

    final borderRadius = BorderRadius.circular(AppTheme.baseRadius);
    final smBorderRadius = BorderRadius.circular(AppTheme.baseRadius - 4);
    final lgBorderRadius = BorderRadius.circular(AppTheme.baseRadius + 4);

    ButtonStyle buttonStyle;

    switch (variant) {
      case AppButtonVariant.outline:
        buttonStyle = OutlinedButton.styleFrom(
          padding: padding,
          minimumSize: Size(minWidth, height),
          maximumSize: Size(double.infinity, height),
          shape: RoundedRectangleBorder(
            borderRadius: size == AppButtonSize.xs
                ? smBorderRadius
                : size == AppButtonSize.lg
                ? lgBorderRadius
                : borderRadius,
            side: BorderSide(color: theme.colorScheme.primary),
          ),
        );
        break;

      case AppButtonVariant.ghost:
      case AppButtonVariant.link:
        buttonStyle = TextButton.styleFrom(
          padding: padding,
          minimumSize: Size(minWidth, height),
          maximumSize: Size(double.infinity, height),
          shape: RoundedRectangleBorder(
            borderRadius: size == AppButtonSize.xs
                ? smBorderRadius
                : size == AppButtonSize.lg
                ? lgBorderRadius
                : borderRadius,
          ),
        );
        break;

      default:
        buttonStyle = FilledButton.styleFrom(
          padding: padding,
          minimumSize: Size(minWidth, height),
          maximumSize: Size(double.infinity, height),
          shape: RoundedRectangleBorder(
            borderRadius: size == AppButtonSize.xs
                ? smBorderRadius
                : size == AppButtonSize.lg
                ? lgBorderRadius
                : borderRadius,
          ),
        );
    }

    return buttonStyle.copyWith(
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return disabledBackground ?? background?.withOpacity(0.12);
        }
        if (variant == AppButtonVariant.outline ||
            variant == AppButtonVariant.ghost ||
            variant == AppButtonVariant.link) {
          return Colors.transparent;
        }
        return background;
      }),

      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return disabledForeground;
        }
        return foreground;
      }),

      overlayColor: overlayColor != null
          ? WidgetStateProperty.all(overlayColor)
          : null,

      elevation: WidgetStateProperty.all(
        variant == AppButtonVariant.ghost || variant == AppButtonVariant.link
            ? 0
            : size == AppButtonSize.xs
            ? 0
            : size == AppButtonSize.sm
            ? 0.5
            : size == AppButtonSize.md
            ? 1
            : 2,
      ),

      side: variant == AppButtonVariant.outline
          ? WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled)) {
                return BorderSide(color: disabledForeground!);
              }
              return BorderSide(color: foreground!);
            })
          : null,

      textStyle: WidgetStateProperty.all(_getTextStyle(context)),

      iconColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return disabledForeground;
        }
        return foreground;
      }),

      iconSize: WidgetStateProperty.all<double>(
        size == AppButtonSize.xs
            ? 14
            : size == AppButtonSize.sm
            ? 16
            : size == AppButtonSize.md
            ? 18
            : size == AppButtonSize.lg
            ? 20
            : 18,
      ),
    );
  }
}
