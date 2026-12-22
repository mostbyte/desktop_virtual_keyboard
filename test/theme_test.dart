import 'package:desktop_virtual_keyboard/desktop_virtual_keyboard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child, {VKTheme? theme}) {
  return MaterialApp(
    theme: ThemeData(extensions: [?theme]),
    home: Scaffold(
      body: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SingleChildScrollView(child: child),
      ),
    ),
  );
}

void main() {
  group('VKTheme токены', () {
    test('light и dark берут значения из макета', () {
      final l = VKTheme.light();
      final d = VKTheme.dark();
      expect(l.keyboardBackground, const Color(0xFFFFFFFF));
      expect(l.keyBackground, const Color(0xFFF2F4F7));
      expect(l.serviceKeyBackground, const Color(0xFFE3E9F1));
      expect(l.keyPressedBackground, const Color(0xFFE7EEFB));
      expect(l.submitKeyBackground, const Color(0xFF1050BA));
      expect(l.keyBorderRadius, 10);
      expect(l.keyboardBorderRadius, 16);
      expect(d.keyboardBackground, const Color(0xFF182135));
      expect(d.keyBackground, const Color(0xFF22304A));
      expect(d.submitKeyBackground, const Color(0xFF4C8DFF));
      expect(d.submitKeyTextColor, const Color(0xFF08142B));
    });

    test('значения по умолчанию сохраняют прежний вид', () {
      const t = VKTheme();
      expect(t.keyboardBackground, const Color(0xFF1A1B1E));
      expect(t.keyPressedScale, 1);
      expect(t.serviceKeyBackground, isNull);
      expect(t.keyBorderColor, Colors.transparent);
      expect(t.keyboardBorderRadius, 16);
    });

    test('copyWith меняет только указанное', () {
      final t = VKTheme.light().copyWith(keyHeight: 60, fontFamily: 'X');
      expect(t.keyHeight, 60);
      expect(t.fontFamily, 'X');
      expect(t.keyBackground, VKTheme.light().keyBackground);
    });

    test('lerp: края и середина', () {
      final l = VKTheme.light();
      final d = VKTheme.dark();
      expect(l.lerp(d, 0).keyBackground, l.keyBackground);
      expect(l.lerp(d, 1).keyBackground, d.keyBackground);
      expect(
        l.lerp(d, 0.5).keyBackground,
        Color.lerp(l.keyBackground, d.keyBackground, 0.5),
      );
      expect(l.lerp(null, 0.5), same(l));
    });
  });

  group('применение темы', () {
    testWidgets('клавиша берёт цвет из ThemeData.extensions', (tester) async {
      await tester.pumpWidget(_wrap(
        FullKeyboard(
          onKeyPressed: (_) {},
          onBackspace: () {},
          onSubmit: () {},
        ),
        theme: VKTheme.dark(),
      ));
      final material = tester.widget<Material>(
        find
            .ancestor(of: find.text('q'), matching: find.byType(Material))
            .first,
      );
      expect(material.color, VKTheme.dark().keyBackground);
    });

    testWidgets('без темы в контексте клавиша выглядит как раньше',
        (tester) async {
      await tester.pumpWidget(_wrap(
        FullKeyboard(
          onKeyPressed: (_) {},
          onBackspace: () {},
          onSubmit: () {},
        ),
      ));
      final material = tester.widget<Material>(
        find
            .ancestor(of: find.text('q'), matching: find.byType(Material))
            .first,
      );
      expect(material.color, const VKTheme().keyBackground);
    });

    testWidgets('нажатая клавиша сжимается и подсвечивается', (tester) async {
      await tester.pumpWidget(_wrap(
        FullKeyboard(
          onKeyPressed: (_) {},
          onBackspace: () {},
          onSubmit: () {},
        ),
        theme: VKTheme.light(),
      ));
      final gesture = await tester.startGesture(tester.getCenter(
        find.text('q'),
      ));
      await tester.pump(const Duration(milliseconds: 200));
      final scale = tester.widget<AnimatedScale>(
        find.ancestor(of: find.text('q'), matching: find.byType(AnimatedScale)),
      );
      expect(scale.scale, 0.95);
      await gesture.up();
      await tester.pump(const Duration(milliseconds: 200));
    });
  });

  group('ревью', () {
    test('lerp с null-полем идёт от фактически рисуемого цвета', () {
      const a = VKTheme(keyBackground: Color(0xFF000000));
      final b = VKTheme.light(); // serviceKeyBackground задан
      final mid = a.lerp(b, 0.5);
      expect(
        mid.serviceKeyBackground,
        Color.lerp(const Color(0xFF000000), b.serviceKeyBackground, 0.5),
      );
      // null с обеих сторон остаётся null
      expect(a.lerp(a, 0.5).serviceKeyBackground, isNull);
      expect(a.lerp(a, 0.5).serviceKeyTextSize, isNull);
    });

    testWidgets('Theme ниже Navigator: клавиатура берёт ту же тему',
        (tester) async {
      final controller = TextEditingController();
      final focus = FocusNode();
      await tester.pumpWidget(MaterialApp(
        home: Theme(
          data: ThemeData(extensions: [VKTheme.dark()]),
          child: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => KeyboardOverlay.showKeyboard(
                  context,
                  owner: 'test',
                  inputType: TextInputType.text,
                  controller: controller,
                  focusNode: focus,
                  onVisibilityChanged: (_) {},
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      final material = tester.widget<Material>(
        find
            .ancestor(of: find.text('q'), matching: find.byType(Material))
            .first,
      );
      expect(material.color, VKTheme.dark().keyBackground);
      KeyboardOverlay.hideKeyboard();
      await tester.pumpAndSettle();
    });

    testWidgets('дефолтные размеры: клавиша, padding панели, нет рамки',
        (tester) async {
      await tester.pumpWidget(_wrap(FullKeyboard(
        onKeyPressed: (_) {},
        onBackspace: () {},
        onSubmit: () {},
      )));
      const t = VKTheme();
      final box = tester.getSize(find
          .ancestor(of: find.text('q'), matching: find.byType(SizedBox))
          .first);
      expect(box, Size(t.keyWidth, t.keyHeight));
      final panel = tester.widget<Container>(find
          .ancestor(of: find.text('q'), matching: find.byType(Container))
          .last);
      expect(panel.padding, const EdgeInsets.all(8));
      final deco = panel.decoration! as BoxDecoration;
      expect(deco.border, isNull);
      expect(deco.borderRadius, BorderRadius.circular(16));
    });
  });
}
