import 'package:desktop_virtual_keyboard/virtual_keyboard_theme.dart';
import 'package:flutter/material.dart';

/// Клавиша клавиатуры: фон, рамка, подсветка и сжатие при нажатии по теме.
class VKKey extends StatefulWidget {
  const VKKey({
    super.key,
    required this.theme,
    required this.width,
    required this.height,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.backgroundColor,
    this.isSubmit = false,
  });

  final VKTheme theme;
  final double width;
  final double height;
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color? backgroundColor;

  /// Клавиша Enter: цветная, без tint-подсветки при нажатии.
  final bool isSubmit;

  @override
  State<VKKey> createState() => _VKKeyState();
}

class _VKKeyState extends State<VKKey> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final t = widget.theme;
    final radius = BorderRadius.circular(t.keyBorderRadius);
    final base = widget.backgroundColor ?? t.keyBackground;
    final pressedColor = widget.isSubmit ? null : t.keyPressedBackground;
    final showBorder = t.keyBorderColor.a > 0;
    return Padding(
      padding: EdgeInsets.all(t.keySpacing / 2),
      child: AnimatedScale(
        scale: _pressed ? t.keyPressedScale : 1,
        duration: const Duration(milliseconds: 80),
        child: Material(
          color: _pressed && pressedColor != null ? pressedColor : base,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: showBorder
                ? BorderSide(color: t.keyBorderColor)
                : BorderSide.none,
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: widget.onTap,
            onLongPress: widget.onLongPress,
            onHighlightChanged: (v) => setState(() => _pressed = v),
            child: SizedBox(
              width: widget.width,
              height: widget.height,
              child: Center(child: widget.child),
            ),
          ),
        ),
      ),
    );
  }
}
