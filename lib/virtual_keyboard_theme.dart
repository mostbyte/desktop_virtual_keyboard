import 'dart:ui' show lerpDouble;

import 'package:desktop_virtual_keyboard/desktop_virtual_keyboard.dart';
import 'package:flutter/material.dart';

/// Где показывать виртуальную клавиатуру.
enum VKPlacement {
  /// Плавающее окно рядом с полем, можно перетаскивать.
  floating,

  /// Панель, прижатая к нижнему краю экрана (как системная OSK).
  docked,
}

/// Тема виртуальной клавиатуры и полей ввода.
///
/// Задаётся глобально через `DesktopVirtualKeyboard.init(theme: ...)` либо
/// кладётся в `ThemeData.extensions` (тогда клавиатуры берут её из контекста).
/// Готовые наборы: [VKTheme.light] и [VKTheme.dark] (токены редизайна кассы).
class VKTheme extends ThemeExtension<VKTheme> {
  const VKTheme({
    this.primaryColor = const Color(0xFF1050BA),
    this.backgroundColor = const Color(0xFFFFFFFF),
    this.hintColor = const Color(0xFFBDBDBD),
    this.textColor = Colors.black,
    this.borderColor = const Color(0xFFBDBDBD),
    this.errorColor = const Color(0xFFD32F2F),
    this.minHeight = 50,
    this.textSize = 14,
    this.highlightRequiredBorder = false,
    // ----- клавиатура -----
    this.keyboardBackground = const Color(0xFF1A1B1E),
    this.keyBackground = const Color(0xFF2D2F33),
    this.keyActiveBackground = Colors.white,
    this.keyTextColor = Colors.white70,
    this.keySecondaryTextColor = Colors.white54,
    this.keyActiveTextColor = Colors.black,
    this.submitKeyBackground = const Color(0xFF1565C0),
    this.backspaceKeyBackground = const Color(0xFFC62828),
    this.keyWidth = 56,
    this.keyHeight = 64,
    this.numberKeyWidth = 110,
    this.numberKeyHeight = 60,
    this.keySpacing = 8,
    this.keyTextSize = 20,
    this.keyBorderRadius = 8,
    // ----- расширение 0.2 (значения по умолчанию = прежний вид) -----
    this.keyboardBorderColor = Colors.transparent,
    this.keyboardBorderRadius = 16,
    this.keyboardPadding = 8,
    this.serviceKeyBackground,
    this.keyBorderColor = Colors.transparent,
    this.keyPressedBackground,
    this.keyPressedScale = 1,
    this.keyHintColor,
    this.submitKeyTextColor,
    this.backspaceKeyTextColor,
    this.serviceKeyTextSize,
    this.fontFamily,
  });

  /// Светлая тема по токенам редизайна (blue #1050BA, ink #00264D).
  factory VKTheme.light() => const VKTheme(
    primaryColor: Color(0xFF1050BA),
    backgroundColor: Color(0xFFF2F4F7),
    hintColor: Color(0xFF71839B),
    textColor: Color(0xFF00264D),
    borderColor: Color(0xFFB9C3D6),
    errorColor: Color(0xFFE51919),
    minHeight: 52,
    textSize: 15,
    keyboardBackground: Color(0xFFFFFFFF),
    keyboardBorderColor: Color(0xFFDCE2EC),
    keyBackground: Color(0xFFF2F4F7),
    serviceKeyBackground: Color(0xFFE3E9F1),
    keyBorderColor: Color(0xFFDCE2EC),
    keyPressedBackground: Color(0xFFE7EEFB),
    keyPressedScale: 0.95,
    keyActiveBackground: Color(0xFF1050BA),
    keyActiveTextColor: Color(0xFFFFFFFF),
    keyTextColor: Color(0xFF00264D),
    keySecondaryTextColor: Color(0xFF71839B),
    keyHintColor: Color(0xFF1050BA),
    submitKeyBackground: Color(0xFF1050BA),
    submitKeyTextColor: Color(0xFFFFFFFF),
    backspaceKeyBackground: Color(0xFFE3E9F1),
    backspaceKeyTextColor: Color(0xFF00264D),
    keyWidth: 54,
    keyHeight: 54,
    numberKeyWidth: 96,
    numberKeyHeight: 54,
    keySpacing: 6,
    keyTextSize: 19,
    serviceKeyTextSize: 14,
    keyBorderRadius: 10,
    keyboardBorderRadius: 16,
    keyboardPadding: 12,
    fontFamily: 'IBM Plex Sans',
  );

  /// Тёмная тема по токенам редизайна (blue #4C8DFF, card #182135).
  factory VKTheme.dark() => const VKTheme(
    primaryColor: Color(0xFF4C8DFF),
    backgroundColor: Color(0xFF0D1320),
    hintColor: Color(0xFF8CA0BC),
    textColor: Color(0xFFEAF0F9),
    borderColor: Color(0xFF3C4A6E),
    errorColor: Color(0xFFFF6B6B),
    minHeight: 52,
    textSize: 15,
    keyboardBackground: Color(0xFF182135),
    keyboardBorderColor: Color(0xFF293450),
    keyBackground: Color(0xFF22304A),
    serviceKeyBackground: Color(0xFF1B2740),
    keyBorderColor: Color(0xFF293450),
    keyPressedBackground: Color(0xFF1C2C4E),
    keyPressedScale: 0.95,
    keyActiveBackground: Color(0xFF4C8DFF),
    keyActiveTextColor: Color(0xFF08142B),
    keyTextColor: Color(0xFFEAF0F9),
    keySecondaryTextColor: Color(0xFF8CA0BC),
    keyHintColor: Color(0xFF4C8DFF),
    submitKeyBackground: Color(0xFF4C8DFF),
    submitKeyTextColor: Color(0xFF08142B),
    backspaceKeyBackground: Color(0xFF1B2740),
    backspaceKeyTextColor: Color(0xFFEAF0F9),
    keyWidth: 54,
    keyHeight: 54,
    numberKeyWidth: 96,
    numberKeyHeight: 54,
    keySpacing: 6,
    keyTextSize: 19,
    serviceKeyTextSize: 14,
    keyBorderRadius: 10,
    keyboardBorderRadius: 16,
    keyboardPadding: 12,
    fontFamily: 'IBM Plex Sans',
  );

  /// Тема из контекста (`ThemeData.extensions`), иначе глобальная.
  static VKTheme of(BuildContext context) =>
      Theme.of(context).extension<VKTheme>() ?? DesktopVirtualKeyboard.theme;

  final Color primaryColor;
  final Color backgroundColor;
  final Color hintColor;
  final Color borderColor;
  final Color textColor;
  final Color errorColor;
  final double minHeight;
  final double textSize;

  /// Всегда подсвечивать обязательные поля (isRequired) рамкой цвета ошибки,
  /// а не только при ошибке валидации.
  final bool highlightRequiredBorder;

  /// Фон панели клавиатуры.
  final Color keyboardBackground;

  /// Фон обычной клавиши.
  final Color keyBackground;

  /// Фон активной клавиши (нажатый shift и т.п.).
  final Color keyActiveBackground;

  /// Цвет текста на клавишах.
  final Color keyTextColor;

  /// Цвет вспомогательного текста на клавишах (подсказки long-press).
  final Color keySecondaryTextColor;

  /// Цвет текста на активной клавише.
  final Color keyActiveTextColor;

  /// Фон клавиши подтверждения (Enter).
  final Color submitKeyBackground;

  /// Фон клавиши удаления (Backspace) на цифровой клавиатуре.
  final Color backspaceKeyBackground;

  /// Ширина буквенной клавиши.
  final double keyWidth;

  /// Высота буквенной клавиши.
  final double keyHeight;

  /// Ширина клавиши цифровой клавиатуры.
  final double numberKeyWidth;

  /// Высота клавиши цифровой клавиатуры.
  final double numberKeyHeight;

  /// Расстояние между клавишами.
  final double keySpacing;

  /// Размер текста на клавишах.
  final double keyTextSize;

  /// Скругление клавиш.
  final double keyBorderRadius;

  /// Цвет рамки панели клавиатуры (прозрачный = без рамки).
  final Color keyboardBorderColor;

  /// Скругление панели клавиатуры.
  final double keyboardBorderRadius;

  /// Внутренний отступ панели клавиатуры.
  final double keyboardPadding;

  /// Фон служебных клавиш (shift, backspace, язык, 123); null = [keyBackground].
  final Color? serviceKeyBackground;

  /// Цвет рамки клавиши (прозрачный = без рамки).
  final Color keyBorderColor;

  /// Фон нажатой клавиши; null = стандартная подсветка InkWell.
  final Color? keyPressedBackground;

  /// Масштаб нажатой клавиши (1 = без анимации).
  final double keyPressedScale;

  /// Цвет маркера альтернативы (long-press); null = [keySecondaryTextColor].
  final Color? keyHintColor;

  /// Цвет значка на клавише Enter; null = [keyTextColor].
  final Color? submitKeyTextColor;

  /// Цвет значка на клавише Backspace; null = [keyTextColor].
  final Color? backspaceKeyTextColor;

  /// Размер текста служебных клавиш; null = 0.8 от [keyTextSize].
  final double? serviceKeyTextSize;

  /// Шрифт клавиш; null = шрифт окружения.
  final String? fontFamily;

  @override
  VKTheme copyWith({
    Color? primaryColor,
    Color? backgroundColor,
    Color? hintColor,
    Color? textColor,
    Color? borderColor,
    Color? errorColor,
    double? minHeight,
    double? textSize,
    bool? highlightRequiredBorder,
    Color? keyboardBackground,
    Color? keyBackground,
    Color? keyActiveBackground,
    Color? keyTextColor,
    Color? keySecondaryTextColor,
    Color? keyActiveTextColor,
    Color? submitKeyBackground,
    Color? backspaceKeyBackground,
    double? keyWidth,
    double? keyHeight,
    double? numberKeyWidth,
    double? numberKeyHeight,
    double? keySpacing,
    double? keyTextSize,
    double? keyBorderRadius,
    Color? keyboardBorderColor,
    double? keyboardBorderRadius,
    double? keyboardPadding,
    Color? serviceKeyBackground,
    Color? keyBorderColor,
    Color? keyPressedBackground,
    double? keyPressedScale,
    Color? keyHintColor,
    Color? submitKeyTextColor,
    Color? backspaceKeyTextColor,
    double? serviceKeyTextSize,
    String? fontFamily,
  }) {
    return VKTheme(
      primaryColor: primaryColor ?? this.primaryColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      hintColor: hintColor ?? this.hintColor,
      textColor: textColor ?? this.textColor,
      borderColor: borderColor ?? this.borderColor,
      errorColor: errorColor ?? this.errorColor,
      minHeight: minHeight ?? this.minHeight,
      textSize: textSize ?? this.textSize,
      highlightRequiredBorder:
          highlightRequiredBorder ?? this.highlightRequiredBorder,
      keyboardBackground: keyboardBackground ?? this.keyboardBackground,
      keyBackground: keyBackground ?? this.keyBackground,
      keyActiveBackground: keyActiveBackground ?? this.keyActiveBackground,
      keyTextColor: keyTextColor ?? this.keyTextColor,
      keySecondaryTextColor:
          keySecondaryTextColor ?? this.keySecondaryTextColor,
      keyActiveTextColor: keyActiveTextColor ?? this.keyActiveTextColor,
      submitKeyBackground: submitKeyBackground ?? this.submitKeyBackground,
      backspaceKeyBackground:
          backspaceKeyBackground ?? this.backspaceKeyBackground,
      keyWidth: keyWidth ?? this.keyWidth,
      keyHeight: keyHeight ?? this.keyHeight,
      numberKeyWidth: numberKeyWidth ?? this.numberKeyWidth,
      numberKeyHeight: numberKeyHeight ?? this.numberKeyHeight,
      keySpacing: keySpacing ?? this.keySpacing,
      keyTextSize: keyTextSize ?? this.keyTextSize,
      keyBorderRadius: keyBorderRadius ?? this.keyBorderRadius,
      keyboardBorderColor: keyboardBorderColor ?? this.keyboardBorderColor,
      keyboardBorderRadius: keyboardBorderRadius ?? this.keyboardBorderRadius,
      keyboardPadding: keyboardPadding ?? this.keyboardPadding,
      serviceKeyBackground: serviceKeyBackground ?? this.serviceKeyBackground,
      keyBorderColor: keyBorderColor ?? this.keyBorderColor,
      keyPressedBackground: keyPressedBackground ?? this.keyPressedBackground,
      keyPressedScale: keyPressedScale ?? this.keyPressedScale,
      keyHintColor: keyHintColor ?? this.keyHintColor,
      submitKeyTextColor: submitKeyTextColor ?? this.submitKeyTextColor,
      backspaceKeyTextColor:
          backspaceKeyTextColor ?? this.backspaceKeyTextColor,
      serviceKeyTextSize: serviceKeyTextSize ?? this.serviceKeyTextSize,
      fontFamily: fontFamily ?? this.fontFamily,
    );
  }

  @override
  VKTheme lerp(ThemeExtension<VKTheme>? other, double t) {
    if (other is! VKTheme) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    // null-поля сравниваем по значению, которое реально рисуется.
    Color? cn(Color? a, Color? b, Color fa, Color fb) {
      if (a == null && b == null) return null;
      return Color.lerp(a ?? fa, b ?? fb, t);
    }

    double d(double a, double b) => lerpDouble(a, b, t)!;
    double? dn(double? a, double? b, double fa, double fb) {
      if (a == null && b == null) return null;
      return lerpDouble(a ?? fa, b ?? fb, t);
    }

    final first = t < 0.5;
    return VKTheme(
      primaryColor: c(primaryColor, other.primaryColor),
      backgroundColor: c(backgroundColor, other.backgroundColor),
      hintColor: c(hintColor, other.hintColor),
      textColor: c(textColor, other.textColor),
      borderColor: c(borderColor, other.borderColor),
      errorColor: c(errorColor, other.errorColor),
      minHeight: d(minHeight, other.minHeight),
      textSize: d(textSize, other.textSize),
      highlightRequiredBorder: first
          ? highlightRequiredBorder
          : other.highlightRequiredBorder,
      keyboardBackground: c(keyboardBackground, other.keyboardBackground),
      keyBackground: c(keyBackground, other.keyBackground),
      keyActiveBackground: c(keyActiveBackground, other.keyActiveBackground),
      keyTextColor: c(keyTextColor, other.keyTextColor),
      keySecondaryTextColor: c(
        keySecondaryTextColor,
        other.keySecondaryTextColor,
      ),
      keyActiveTextColor: c(keyActiveTextColor, other.keyActiveTextColor),
      submitKeyBackground: c(submitKeyBackground, other.submitKeyBackground),
      backspaceKeyBackground: c(
        backspaceKeyBackground,
        other.backspaceKeyBackground,
      ),
      keyWidth: d(keyWidth, other.keyWidth),
      keyHeight: d(keyHeight, other.keyHeight),
      numberKeyWidth: d(numberKeyWidth, other.numberKeyWidth),
      numberKeyHeight: d(numberKeyHeight, other.numberKeyHeight),
      keySpacing: d(keySpacing, other.keySpacing),
      keyTextSize: d(keyTextSize, other.keyTextSize),
      keyBorderRadius: d(keyBorderRadius, other.keyBorderRadius),
      keyboardBorderColor: c(keyboardBorderColor, other.keyboardBorderColor),
      keyboardBorderRadius: d(keyboardBorderRadius, other.keyboardBorderRadius),
      keyboardPadding: d(keyboardPadding, other.keyboardPadding),
      serviceKeyBackground: cn(
        serviceKeyBackground,
        other.serviceKeyBackground,
        keyBackground,
        other.keyBackground,
      ),
      keyBorderColor: c(keyBorderColor, other.keyBorderColor),
      keyPressedBackground: cn(
        keyPressedBackground,
        other.keyPressedBackground,
        keyBackground,
        other.keyBackground,
      ),
      keyPressedScale: d(keyPressedScale, other.keyPressedScale),
      keyHintColor: cn(
        keyHintColor,
        other.keyHintColor,
        keySecondaryTextColor,
        other.keySecondaryTextColor,
      ),
      submitKeyTextColor: cn(
        submitKeyTextColor,
        other.submitKeyTextColor,
        keyTextColor,
        other.keyTextColor,
      ),
      backspaceKeyTextColor: cn(
        backspaceKeyTextColor,
        other.backspaceKeyTextColor,
        keyTextColor,
        other.keyTextColor,
      ),
      serviceKeyTextSize: dn(
        serviceKeyTextSize,
        other.serviceKeyTextSize,
        keyTextSize * 0.8,
        other.keyTextSize * 0.8,
      ),
      fontFamily: first ? fontFamily : other.fontFamily,
    );
  }
}
