import 'dart:ui' show Color;

import 'package:flutter_test/flutter_test.dart';
import 'package:seat3dmap/seat3dmap.dart';
import 'package:seat3dmap/src/bridge.dart';

void main() {
  test('command scripts call the host page and end in true', () {
    expect(setLangScript(Seat3DMapLang.ar), 'window.Seat3DMapHost&&window.Seat3DMapHost.setLang("ar");true;');
    expect(setThemeScript(Seat3DMapTheme.dark), 'window.Seat3DMapHost&&window.Seat3DMapHost.setTheme("dark");true;');
    expect(clearSelectionScript(), 'window.Seat3DMapHost&&window.Seat3DMapHost.clearSelection();true;');
    expect(setAccentScript('#0b5fff'), 'window.Seat3DMapHost&&window.Seat3DMapHost.setAccent("#0b5fff");true;');
    expect(setAccentScript(null), 'window.Seat3DMapHost&&window.Seat3DMapHost.setAccent(null);true;');
    expect(commandScript('setLang', '</script>'), r'window.Seat3DMapHost&&window.Seat3DMapHost.setLang("\u003c/script>");true;');
  });

  test('every language and theme has its script', () {
    for (final lang in Seat3DMapLang.values) {
      expect(setLangScript(lang), contains('setLang("${lang.code}")'));
    }
    for (final theme in Seat3DMapTheme.values) {
      expect(setThemeScript(theme), contains('setTheme("${theme.code}")'));
    }
  });

  test('calls wait for the page, keeping the latest of each kind in order', () async {
    final controller = Seat3DMapController();
    final ran = <String>[];
    await controller.setLang(Seat3DMapLang.en);
    await controller.clearSelection();
    await controller.setLang(Seat3DMapLang.he);
    expect(controller.isAttached, isFalse);
    expect(ran, isEmpty);

    controller.debugAttach((script) async => ran.add(script));
    expect(controller.isAttached, isTrue);
    expect(ran, [clearSelectionScript(), setLangScript(Seat3DMapLang.he)]);

    await controller.setTheme(Seat3DMapTheme.light);
    await controller.clearSelection();
    await controller.setAccent(const Color(0xFF0B5FFF));
    expect(ran.sublist(2), [setThemeScript(Seat3DMapTheme.light), clearSelectionScript(), setAccentScript('#0b5fff')]);
  });

  test('errors from the WebView reach the caller once attached', () async {
    final controller = Seat3DMapController()..debugAttach((script) async => throw StateError('no page'));
    expect(controller.clearSelection(), throwsStateError);
  });
}
