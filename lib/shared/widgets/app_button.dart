import 'package:flutter/material.dart';

enum AppButtonVariant { primary, secondary, outlined }

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool compact;
  final bool expand;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.compact = false,
    this.expand = false,
  });

  bool get _isEnabled => onPressed != null && !isLoading;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(30);
    final EdgeInsets padding = compact
        ? const EdgeInsets.symmetric(horizontal: 14, vertical: 6)
        : const EdgeInsets.symmetric(horizontal: 20, vertical: 12);

    Color backgroundColor;
    Color foregroundColor;
    BoxBorder? border;

    switch (variant) {
      case AppButtonVariant.primary:
        backgroundColor = _isEnabled ? Colors.black : Colors.grey.shade300;
        foregroundColor = _isEnabled ? Colors.white : Colors.grey.shade600;
        border = null;
      case AppButtonVariant.secondary:
        backgroundColor = _isEnabled ? Colors.white : Colors.grey.shade100;
        foregroundColor = _isEnabled ? Colors.black : Colors.grey.shade500;
        border = Border.all(
          color: _isEnabled ? Colors.grey.shade400 : Colors.grey.shade300,
        );
      case AppButtonVariant.outlined:
        backgroundColor = Colors.transparent;
        foregroundColor = _isEnabled ? Colors.black : Colors.grey.shade500;
        border = Border.all(
          color: _isEnabled ? Colors.grey.shade500 : Colors.grey.shade300,
        );
    }

    Widget content;
    if (isLoading) {
      content = SizedBox(
        height: compact ? 14 : 18,
        width: compact ? 14 : 18,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(foregroundColor),
        ),
      );
    } else {
      final Text textWidget = Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: compact ? 12 : 14,
          fontWeight: FontWeight.w600,
          color: foregroundColor,
        ),
      );

      if (icon != null) {
        content = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: compact ? 14 : 18, color: foregroundColor),
            SizedBox(width: compact ? 4 : 8),
            textWidget,
          ],
        );
      } else {
        content = textWidget;
      }
    }

    Widget button = Material(
      color: backgroundColor,
      shape: RoundedRectangleBorder(borderRadius: radius),
      child: InkWell(
        onTap: _isEnabled ? onPressed : null,
        borderRadius: radius,
        child: Container(
          decoration: BoxDecoration(
            border: border,
            borderRadius: radius,
          ),
          padding: padding,
          alignment: Alignment.center,
          child: content,
        ),
      ),
    );

    if (expand) {
      button = SizedBox(width: double.infinity, child: button);
    }

    return button;
  }
}