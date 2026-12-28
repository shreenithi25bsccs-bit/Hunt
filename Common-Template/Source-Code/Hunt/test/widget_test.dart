import 'dart:convert';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hobby_hunt/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pressCtrlS(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await tester.sendKeyDownEvent(LogicalKeyboardKey.keyS);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.keyS);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  await tester.pumpAndSettle();
}

Future<void> _pumpHobbyHuntApp(WidgetTester tester) async {
  await tester.pumpWidget(const HobbyHuntApp());
  await tester.pumpAndSettle();
}

Future<void> _tapVisible(WidgetTester tester, String label) async {
  final finder = find.text(label);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _tapKey(WidgetTester tester, Key key) async {
  final finder = find.byKey(key);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _tapTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(label),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _drawOnCanvas(WidgetTester tester) async {
  final canvas = find.byKey(const ValueKey('drawing-canvas'));
  final center = tester.getCenter(canvas);
  final gesture = await tester.startGesture(
    center,
    kind: PointerDeviceKind.mouse,
  );
  await gesture.moveTo(center + const Offset(45, 28));
  await gesture.up();
  await tester.pump();
}

Future<void> _completeQuiz(WidgetTester tester, List<String> choices) async {
  for (final choice in choices) {
    await _tapVisible(tester, choice);
  }
  await _tapVisible(tester, 'Save reflection');
  expect(find.text('Activity Completed'), findsOneWidget);
  await _tapVisible(tester, 'Done');
}

Future<void> _completeInterestQuiz(
  WidgetTester tester,
  List<String> choices,
) async {
  for (final choice in choices) {
    await _tapVisible(tester, choice);
  }
  await _tapVisible(tester, 'Submit quiz');
  expect(find.text('Activity Completed'), findsOneWidget);
  await _tapVisible(tester, 'Done');
}

Future<void> _tapActivity(WidgetTester tester, String label) async {
  final finder = find.text(label);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _skipDrawingReflection(WidgetTester tester) async {
  expect(find.text('A quick drawing check-in'), findsOneWidget);
  await tester.tap(find.text('Skip for now'));
  await tester.pumpAndSettle();
}

Future<void> _skipMandalaReflection(WidgetTester tester) async {
  expect(find.text('A quick mandala check-in'), findsOneWidget);
  await tester.tap(find.text('Skip for now'));
  await tester.pumpAndSettle();
}

Future<void> _skipMakeupReflection(WidgetTester tester) async {
  expect(find.text('A quick makeup check-in'), findsOneWidget);
  await tester.tap(find.text('Skip for now'));
  await tester.pumpAndSettle();
}

Future<void> _skipMoodCheckIn(WidgetTester tester) async {
  expect(find.text('Skip mood'), findsOneWidget);
  await tester.tap(find.text('Skip mood'));
  await tester.pumpAndSettle();
}

Future<void> _leaveStudio(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Back'));
  await tester.pumpAndSettle();
  await _skipMoodCheckIn(tester);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('home shows the three HobbyHunt activities', (tester) async {
    await _pumpHobbyHuntApp(tester);

    expect(find.text('Drawing'), findsOneWidget);
    expect(find.text('Mandala Art'), findsOneWidget);
    expect(find.text('Makeup Artist'), findsOneWidget);
  });

  testWidgets('drawing studio accepts mouse strokes and can undo them', (
    tester,
  ) async {
    await _pumpHobbyHuntApp(tester);
    await _tapActivity(tester, 'Start drawing');
    await _skipMoodCheckIn(tester);

    expect(find.text('Drawing Studio'), findsOneWidget);
    expect(find.byTooltip('Violet'), findsOneWidget);

    final canvas = find.byKey(const ValueKey('drawing-canvas'));
    final center = tester.getCenter(canvas);
    final gesture = await tester.startGesture(
      center,
      kind: PointerDeviceKind.mouse,
    );
    await gesture.moveTo(center + const Offset(45, 28));
    await gesture.up();
    await tester.pump();

    final undoButton = tester.widget<OutlinedButton>(
      find.ancestor(
        of: find.text('Undo'),
        matching: find.byType(OutlinedButton),
      ),
    );
    expect(undoButton.onPressed, isNotNull);

    await tester.ensureVisible(find.text('Undo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Undo'));
    await tester.pump();

    final disabledUndoButton = tester.widget<OutlinedButton>(
      find.ancestor(
        of: find.text('Undo'),
        matching: find.byType(OutlinedButton),
      ),
    );
    expect(disabledUndoButton.onPressed, isNull);
  });

  testWidgets('starting a new drawing keeps the previous canvas available', (
    tester,
  ) async {
    await _pumpHobbyHuntApp(tester);
    await _tapActivity(tester, 'Start drawing');
    await _skipMoodCheckIn(tester);

    final canvas = find.byKey(const ValueKey('drawing-canvas'));
    final center = tester.getCenter(canvas);
    final gesture = await tester.startGesture(
      center,
      kind: PointerDeviceKind.mouse,
    );
    await gesture.moveTo(center + const Offset(45, 28));
    await gesture.up();
    await tester.pump();

    await tester.ensureVisible(find.text('Start new drawing'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start new drawing'));
    await tester.pumpAndSettle();
    await _skipMoodCheckIn(tester);

    var undoButton = tester.widget<OutlinedButton>(
      find.ancestor(
        of: find.text('Undo'),
        matching: find.byType(OutlinedButton),
      ),
    );
    expect(undoButton.onPressed, isNull);

    await _leaveStudio(tester);
    undoButton = tester.widget<OutlinedButton>(
      find.ancestor(
        of: find.text('Undo'),
        matching: find.byType(OutlinedButton),
      ),
    );
    expect(undoButton.onPressed, isNotNull);
  });

  testWidgets('clear asks for confirmation before removing the drawing', (
    tester,
  ) async {
    await _pumpHobbyHuntApp(tester);
    await _tapActivity(tester, 'Start drawing');
    await _skipMoodCheckIn(tester);

    final canvas = find.byKey(const ValueKey('drawing-canvas'));
    final center = tester.getCenter(canvas);
    final gesture = await tester.startGesture(center);
    await gesture.moveTo(center + const Offset(30, 20));
    await gesture.up();
    await tester.pump();

    await tester.ensureVisible(find.text('Clear'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(find.text('Start fresh?'), findsOneWidget);

    await tester.tap(find.text('Clear canvas'));
    await tester.pumpAndSettle();

    final undoButton = tester.widget<OutlinedButton>(
      find.ancestor(
        of: find.text('Undo'),
        matching: find.byType(OutlinedButton),
      ),
    );
    expect(undoButton.onPressed, isNull);
  });

  testWidgets('saving drawings appends separate items to My Gallery', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await _pumpHobbyHuntApp(tester);
    await _tapActivity(tester, 'Start drawing');
    await _skipMoodCheckIn(tester);

    final canvas = find.byKey(const ValueKey('drawing-canvas'));
    final center = tester.getCenter(canvas);
    final gesture = await tester.startGesture(
      center,
      kind: PointerDeviceKind.mouse,
    );
    await gesture.moveTo(center + const Offset(45, 28));
    await gesture.up();
    await tester.pump();

    await tester.tap(find.text('Save drawing'));
    await tester.pumpAndSettle();
    expect(find.text('A quick drawing check-in'), findsOneWidget);
    expect(
      find.text('Saved to your gallery. Older drawings are safe.'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Relaxed'));
    await tester.tap(find.text('Relaxed'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Yes, I did!'));
    await tester.tap(find.text('Yes, I did!'));
    await tester.pumpAndSettle();
    final saveReflectionButton = tester.widget<FilledButton>(
      find.ancestor(
        of: find.text('Save reflection'),
        matching: find.byType(FilledButton),
      ),
    );
    expect(saveReflectionButton.onPressed, isNotNull);
    await tester.tap(find.text('Save reflection'));
    await tester.pumpAndSettle();
    expect(find.text('Activity Completed'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    var preferences = await SharedPreferences.getInstance();
    final firstSavedDrawing = SavedDrawing.fromJson(
      preferences.getStringList(DrawingGalleryStore.storageKey)!.first,
    );
    expect(firstSavedDrawing.feeling, 'Relaxed');
    expect(firstSavedDrawing.enjoyment, 'Yes, I did!');
    expect(
      preferences.getStringList(DrawingGalleryStore.storageKey),
      hasLength(1),
    );

    await tester.tap(find.byTooltip('My Gallery'));
    await tester.pumpAndSettle();
    expect(find.text('My Gallery'), findsOneWidget);
    expect(find.text('Drawing'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save drawing'));
    await tester.pumpAndSettle();
    await _skipDrawingReflection(tester);

    preferences = await SharedPreferences.getInstance();
    expect(
      preferences.getStringList(DrawingGalleryStore.storageKey),
      hasLength(2),
    );
  });

  testWidgets('mandala studio offers designs and colors clicked sections', (
    tester,
  ) async {
    await _pumpHobbyHuntApp(tester);
    await _tapActivity(tester, 'Color a mandala');
    await _skipMoodCheckIn(tester);

    expect(find.text('Mandala Studio'), findsOneWidget);
    expect(find.text('Lotus'), findsOneWidget);
    expect(find.text('Daisy'), findsOneWidget);
    expect(find.text('Starburst'), findsOneWidget);

    await tester.ensureVisible(find.byTooltip('Coral'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Coral'));
    final canvas = tester.getRect(find.byKey(const ValueKey('mandala-canvas')));
    await tester.tapAt(canvas.center + Offset(0, -canvas.width * 0.27 * 0.46));
    await tester.pump();
    expect(find.text('1 section colored'), findsOneWidget);

    await tester.ensureVisible(find.text('Daisy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Daisy'));
    await tester.pumpAndSettle();
    expect(find.text('0 sections colored'), findsOneWidget);
  });

  testWidgets('saving mandalas keeps separate versions in My Gallery', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await _pumpHobbyHuntApp(tester);
    await _tapActivity(tester, 'Color a mandala');
    await _skipMoodCheckIn(tester);

    final canvas = tester.getRect(find.byKey(const ValueKey('mandala-canvas')));
    await tester.tapAt(canvas.center + Offset(0, -canvas.width * 0.27 * 0.46));
    await tester.pump();

    await tester.tap(find.text('Save mandala'));
    await tester.pumpAndSettle();
    expect(find.text('A quick mandala check-in'), findsOneWidget);
    expect(
      find.text('Mandala saved to My Gallery. Older creations are safe.'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Bright'));
    await tester.tap(find.text('Bright'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Very relaxed'));
    await tester.tap(find.text('Very relaxed'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Loved it'));
    await tester.tap(find.text('Loved it'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save reflection'));
    await tester.pumpAndSettle();
    expect(find.text('Activity Completed'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    var preferences = await SharedPreferences.getInstance();
    final firstSavedMandala = SavedMandala.fromJson(
      preferences.getStringList(MandalaGalleryStore.storageKey)!.first,
    );
    expect(firstSavedMandala.colorMood, 'Bright');
    expect(firstSavedMandala.relaxation, 'Very relaxed');
    expect(firstSavedMandala.enjoyment, 'Loved it');
    expect(
      preferences.getStringList(MandalaGalleryStore.storageKey),
      hasLength(1),
    );

    await tester.tap(find.byTooltip('My Gallery'));
    await tester.pumpAndSettle();
    expect(find.text('Mandala Art'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save mandala'));
    await tester.pumpAndSettle();
    await _skipMandalaReflection(tester);
    preferences = await SharedPreferences.getInstance();
    expect(
      preferences.getStringList(MandalaGalleryStore.storageKey),
      hasLength(2),
    );
  });

  testWidgets(
    'starting new mandalas cycles designs without removing old work',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await MandalaGalleryStore.save(
        design: const MandalaDesign('Lotus', [8, 12, 16]),
        coloredPetals: [
          List<Color?>.filled(8, Colors.pink),
          List<Color?>.filled(12, null),
          List<Color?>.filled(16, null),
        ],
        centerColor: Colors.amber,
      );

      await _pumpHobbyHuntApp(tester);
      await _tapActivity(tester, 'Color a mandala');
      await _skipMoodCheckIn(tester);
      var canvas = tester.getRect(find.byKey(const ValueKey('mandala-canvas')));
      await tester.tapAt(canvas.center);
      await tester.pump();
      expect(find.text('1 section colored'), findsOneWidget);

      await tester.ensureVisible(find.text('Start new mandala'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start new mandala'));
      await tester.pumpAndSettle();
      await _skipMoodCheckIn(tester);
      expect(find.text('Daisy'), findsOneWidget);
      expect(find.text('0 sections colored'), findsOneWidget);

      await tester.ensureVisible(find.text('Start new mandala'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start new mandala'));
      await tester.pumpAndSettle();
      await _skipMoodCheckIn(tester);
      expect(find.text('Starburst'), findsOneWidget);
      expect(find.text('0 sections colored'), findsOneWidget);

      await _leaveStudio(tester);
      expect(find.text('Daisy'), findsOneWidget);
      expect(find.text('0 sections colored'), findsOneWidget);
      await _leaveStudio(tester);
      expect(find.text('Lotus'), findsOneWidget);
      expect(find.text('1 section colored'), findsOneWidget);

      final savedMandalas = await MandalaGalleryStore.load();
      expect(savedMandalas, hasLength(1));
    },
  );

  testWidgets('makeup studio previews different products and shades', (
    tester,
  ) async {
    await _pumpHobbyHuntApp(tester);
    await tester.ensureVisible(find.text('Try a look'));
    await tester.pumpAndSettle();
    await _tapActivity(tester, 'Try a look');
    await _skipMoodCheckIn(tester);

    expect(find.text('Makeup Artist Studio'), findsOneWidget);
    expect(find.byKey(const ValueKey('makeup-face')), findsOneWidget);

    await tester.tap(find.text('Eyeshadow'));
    await tester.ensureVisible(find.byTooltip('Golden'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Golden'));
    await tester.pump();
    expect(find.text('Eyeshadow • Golden'), findsOneWidget);

    var face = tester.widget<CustomPaint>(
      find.byKey(const ValueKey('makeup-face')),
    );
    expect(
      (face.painter! as MakeupFacePainter).eyeshadow,
      const Color(0xFFD9A842),
    );

    await tester.tap(find.text('Blush'));
    await tester.ensureVisible(find.byTooltip('Raspberry'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Raspberry'));
    await tester.pump();
    expect(find.text('Blush • Raspberry'), findsOneWidget);

    face = tester.widget<CustomPaint>(
      find.byKey(const ValueKey('makeup-face')),
    );
    expect((face.painter! as MakeupFacePainter).blush, const Color(0xFFB63F68));
  });

  testWidgets('saving makeup looks preserves each version in My Gallery', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await _pumpHobbyHuntApp(tester);
    await tester.ensureVisible(find.text('Try a look'));
    await tester.pumpAndSettle();
    await _tapActivity(tester, 'Try a look');
    await _skipMoodCheckIn(tester);

    await tester.tap(find.text('Eyeshadow'));
    await tester.ensureVisible(find.byTooltip('Golden'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Golden'));
    await tester.ensureVisible(find.text('Save look'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save look'));
    await tester.pumpAndSettle();
    expect(find.text('A quick makeup check-in'), findsOneWidget);
    expect(
      find.text('Makeup look saved to My Gallery. Older looks are safe.'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Yes!'));
    await tester.tap(find.text('Yes!'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Easy'));
    await tester.tap(find.text('Easy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save reflection'));
    await tester.pumpAndSettle();
    expect(find.text('Activity Completed'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    var preferences = await SharedPreferences.getInstance();
    final firstSavedLook = SavedMakeupLook.fromJson(
      preferences.getStringList(MakeupGalleryStore.storageKey)!.first,
    );
    expect(firstSavedLook.enjoyment, 'Yes!');
    expect(firstSavedLook.ease, 'Easy');
    expect(
      preferences.getStringList(MakeupGalleryStore.storageKey),
      hasLength(1),
    );

    await tester.tap(find.text('Lipstick'));
    await tester.ensureVisible(find.byTooltip('Plum'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Plum'));
    await tester.ensureVisible(find.text('Save look'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save look'));
    await tester.pumpAndSettle();
    await _skipMakeupReflection(tester);

    preferences = await SharedPreferences.getInstance();
    final savedLooks = preferences.getStringList(MakeupGalleryStore.storageKey);
    expect(savedLooks, hasLength(2));
    expect(
      SavedMakeupLook.fromJson(savedLooks![0]).eyeshadow,
      const Color(0xFFD9A842),
    );
    expect(
      SavedMakeupLook.fromJson(savedLooks[1]).lipstick,
      const Color(0xFF895A9C),
    );

    await tester.tap(find.byTooltip('My Gallery'));
    await tester.pumpAndSettle();
    expect(find.text('Makeup Look'), findsNWidgets(2));
  });

  testWidgets('starting new makeup opens a fresh face and keeps old looks', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await _pumpHobbyHuntApp(tester);
    await tester.ensureVisible(find.text('Try a look'));
    await tester.pumpAndSettle();
    await _tapActivity(tester, 'Try a look');
    await _skipMoodCheckIn(tester);

    await tester.tap(find.text('Lipstick'));
    await tester.ensureVisible(find.byTooltip('Plum'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Plum'));
    await tester.ensureVisible(find.text('Save look'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save look'));
    await tester.pumpAndSettle();
    await _skipMakeupReflection(tester);

    await tester.ensureVisible(find.text('Start new makeup'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start new makeup'));
    await tester.pumpAndSettle();
    await _skipMoodCheckIn(tester);
    expect(find.text('Lipstick • Rose'), findsOneWidget);

    var face = tester.widget<CustomPaint>(
      find.byKey(const ValueKey('makeup-face')),
    );
    expect(
      (face.painter! as MakeupFacePainter).lipstick,
      const Color(0xFFD66C83),
    );

    await _leaveStudio(tester);
    expect(find.text('Lipstick • Plum'), findsOneWidget);
    face = tester.widget<CustomPaint>(
      find.byKey(const ValueKey('makeup-face')),
    );
    expect(
      (face.painter! as MakeupFacePainter).lipstick,
      const Color(0xFF895A9C),
    );

    final savedLooks = await MakeupGalleryStore.load();
    expect(savedLooks, hasLength(1));
  });

  testWidgets('Ctrl+S saves current work in all three studios separately', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await _pumpHobbyHuntApp(tester);

    await _tapActivity(tester, 'Start drawing');
    await _skipMoodCheckIn(tester);
    final drawingCanvas = find.byKey(const ValueKey('drawing-canvas'));
    final drawingCenter = tester.getCenter(drawingCanvas);
    final gesture = await tester.startGesture(
      drawingCenter,
      kind: PointerDeviceKind.mouse,
    );
    await gesture.moveTo(drawingCenter + const Offset(45, 28));
    await gesture.up();
    await tester.pump();

    await _pressCtrlS(tester);
    await _skipDrawingReflection(tester);
    var preferences = await SharedPreferences.getInstance();
    var savedDrawings = preferences.getStringList(
      DrawingGalleryStore.storageKey,
    )!;
    expect(savedDrawings, hasLength(1));
    final firstDrawing = savedDrawings.first;
    await _pressCtrlS(tester);
    await _skipDrawingReflection(tester);
    savedDrawings = preferences.getStringList(DrawingGalleryStore.storageKey)!;
    expect(savedDrawings, hasLength(2));
    expect(savedDrawings.first, firstDrawing);

    await _leaveStudio(tester);
    await _tapActivity(tester, 'Color a mandala');
    await _skipMoodCheckIn(tester);
    var mandalaCanvas = tester.getRect(
      find.byKey(const ValueKey('mandala-canvas')),
    );
    await tester.tapAt(
      mandalaCanvas.center + Offset(0, -mandalaCanvas.width * 0.27 * 0.46),
    );
    await tester.pump();

    await _pressCtrlS(tester);
    await _skipMandalaReflection(tester);
    var savedMandalas = preferences.getStringList(
      MandalaGalleryStore.storageKey,
    )!;
    expect(savedMandalas, hasLength(1));
    final firstMandala = savedMandalas.first;
    await tester.tap(find.text('Daisy'));
    mandalaCanvas = tester.getRect(
      find.byKey(const ValueKey('mandala-canvas')),
    );
    await tester.tapAt(mandalaCanvas.center);
    await tester.pump();
    await _pressCtrlS(tester);
    await _skipMandalaReflection(tester);
    savedMandalas = preferences.getStringList(MandalaGalleryStore.storageKey)!;
    expect(savedMandalas, hasLength(2));
    expect(savedMandalas.first, firstMandala);

    await _leaveStudio(tester);
    await tester.ensureVisible(find.text('Try a look'));
    await tester.pumpAndSettle();
    await _tapActivity(tester, 'Try a look');
    await _skipMoodCheckIn(tester);
    await tester.tap(find.text('Eyeshadow'));
    await tester.ensureVisible(find.byTooltip('Golden'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Golden'));
    await _pressCtrlS(tester);
    await _skipMakeupReflection(tester);

    preferences = await SharedPreferences.getInstance();
    var savedLooks = preferences.getStringList(MakeupGalleryStore.storageKey)!;
    expect(savedLooks, hasLength(1));
    final firstLook = savedLooks.first;
    await tester.tap(find.text('Lipstick'));
    await tester.ensureVisible(find.byTooltip('Plum'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Plum'));
    await _pressCtrlS(tester);
    await _skipMakeupReflection(tester);
    savedLooks = preferences.getStringList(MakeupGalleryStore.storageKey)!;
    expect(savedLooks, hasLength(2));
    expect(savedLooks.first, firstLook);

    final galleryItems = await MyGalleryStore.load();
    expect(galleryItems.where((item) => item.title == 'Drawing'), hasLength(2));
    expect(
      galleryItems.where((item) => item.title == 'Mandala Art'),
      hasLength(2),
    );
    expect(
      galleryItems.where((item) => item.title == 'Makeup Look'),
      hasLength(2),
    );
  });

  testWidgets('My Gallery shows dated picture cards for all three activities', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await DrawingGalleryStore.save(
      canvasSize: const Size(100, 100),
      strokes: [
        DrawingStroke(
          color: Colors.deepPurple,
          width: 5,
          points: const [Offset(10, 10), Offset(80, 80)],
        ),
      ],
    );
    await MandalaGalleryStore.save(
      design: const MandalaDesign('Lotus', [8, 12, 16]),
      coloredPetals: [
        List<Color?>.filled(8, Colors.pink),
        List<Color?>.filled(12, null),
        List<Color?>.filled(16, null),
      ],
      centerColor: Colors.amber,
    );
    await MakeupGalleryStore.save(
      lipstick: Colors.pink,
      eyeshadow: Colors.deepPurple,
      blush: Colors.orange,
    );

    await _pumpHobbyHuntApp(tester);
    await tester.tap(find.byTooltip('My Gallery'));
    await tester.pumpAndSettle();

    expect(find.text('Your creative moments'), findsOneWidget);
    expect(find.text('3 saves'), findsOneWidget);
    expect(find.byType(SavedGalleryItemTile), findsNWidgets(3));
    expect(find.text('Drawing'), findsOneWidget);
    expect(find.text('Mandala Art'), findsOneWidget);
    expect(find.text('Makeup Look'), findsOneWidget);
    expect(find.byIcon(Icons.calendar_today_rounded), findsNWidgets(3));
  });

  testWidgets('each activity shows its own previous artwork panel', (
    tester,
  ) async {
    await DrawingGalleryStore.save(
      canvasSize: const Size(100, 100),
      strokes: [
        DrawingStroke(
          color: Colors.deepPurple,
          width: 5,
          points: const [Offset(10, 10), Offset(80, 80)],
        ),
      ],
    );
    await MandalaGalleryStore.save(
      design: const MandalaDesign('Lotus', [8, 12, 16]),
      coloredPetals: [
        List<Color?>.filled(8, Colors.pink),
        List<Color?>.filled(12, null),
        List<Color?>.filled(16, null),
      ],
      centerColor: Colors.amber,
    );
    await MakeupGalleryStore.save(
      lipstick: Colors.pink,
      eyeshadow: Colors.deepPurple,
      blush: Colors.orange,
    );
    await _pumpHobbyHuntApp(tester);

    await _tapActivity(tester, 'Start drawing');
    await _skipMoodCheckIn(tester);
    expect(find.text('Past drawings'), findsOneWidget);
    expect(find.byType(PreviousArtworkTile), findsOneWidget);

    await _leaveStudio(tester);
    await _tapActivity(tester, 'Color a mandala');
    await _skipMoodCheckIn(tester);
    expect(find.text('Past mandalas'), findsOneWidget);
    expect(find.byType(PreviousArtworkTile), findsOneWidget);

    await _leaveStudio(tester);
    await tester.ensureVisible(find.text('Try a look'));
    await tester.pumpAndSettle();
    await _tapActivity(tester, 'Try a look');
    await _skipMoodCheckIn(tester);
    expect(find.text('Past makeup looks'), findsOneWidget);
    expect(find.byType(PreviousArtworkTile), findsOneWidget);
  });

  testWidgets('opening a previous drawing keeps the current canvas intact', (
    tester,
  ) async {
    await DrawingGalleryStore.save(
      canvasSize: const Size(100, 100),
      strokes: [
        DrawingStroke(
          color: Colors.deepPurple,
          width: 5,
          points: const [Offset(10, 10), Offset(80, 80)],
        ),
      ],
    );
    await _pumpHobbyHuntApp(tester);
    await _tapActivity(tester, 'Start drawing');
    await _skipMoodCheckIn(tester);

    final canvas = find.byKey(const ValueKey('drawing-canvas'));
    final center = tester.getCenter(canvas);
    final gesture = await tester.startGesture(
      center,
      kind: PointerDeviceKind.mouse,
    );
    await gesture.moveTo(center + const Offset(45, 28));
    await gesture.up();
    await tester.pump();

    await tester.pumpAndSettle();
    await tester.tap(find.byType(PreviousArtworkTile).first);
    await tester.pumpAndSettle();
    expect(find.byType(ArtworkViewerPage), findsOneWidget);
    expect(
      find.text('Read-only preview. Your current canvas is unchanged.'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    final undoButton = tester.widget<OutlinedButton>(
      find.ancestor(
        of: find.text('Undo'),
        matching: find.byType(OutlinedButton),
      ),
    );
    expect(undoButton.onPressed, isNotNull);
  });

  test(
    'artwork is isolated by profile and legacy saves stay with Me',
    () async {
      final teacherSession = await ProfileStore.create('Teacher');
      final teacherId = teacherSession.activeProfile.id;

      await DrawingGalleryStore.save(
        profileId: ProfileStore.defaultProfileId,
        canvasSize: const Size(100, 100),
        strokes: const [],
      );
      await DrawingGalleryStore.save(
        profileId: teacherId,
        canvasSize: const Size(100, 100),
        strokes: const [],
      );
      await MandalaGalleryStore.save(
        profileId: ProfileStore.defaultProfileId,
        design: const MandalaDesign('Lotus', [8, 12, 16]),
        coloredPetals: [
          List<Color?>.filled(8, Colors.pink),
          List<Color?>.filled(12, null),
          List<Color?>.filled(16, null),
        ],
        centerColor: Colors.amber,
      );
      await MandalaGalleryStore.save(
        profileId: teacherId,
        design: const MandalaDesign('Daisy', [6, 10, 14]),
        coloredPetals: [
          List<Color?>.filled(6, Colors.blue),
          List<Color?>.filled(10, null),
          List<Color?>.filled(14, null),
        ],
        centerColor: Colors.green,
      );
      await MakeupGalleryStore.save(
        profileId: ProfileStore.defaultProfileId,
        lipstick: Colors.pink,
        eyeshadow: Colors.deepPurple,
        blush: Colors.orange,
      );
      await MakeupGalleryStore.save(
        profileId: teacherId,
        lipstick: Colors.red,
        eyeshadow: Colors.blue,
        blush: Colors.pink,
      );

      final meItems = await MyGalleryStore.load(
        profileId: ProfileStore.defaultProfileId,
      );
      final teacherItems = await MyGalleryStore.load(profileId: teacherId);
      expect(meItems, hasLength(3));
      expect(teacherItems, hasLength(3));
      expect(
        teacherItems.every(
          (item) =>
              item.drawing?.profileId == teacherId ||
              item.mandala?.profileId == teacherId ||
              item.makeup?.profileId == teacherId,
        ),
        isTrue,
      );

      final preferences = await SharedPreferences.getInstance();
      await preferences.setStringList(DrawingGalleryStore.storageKey, [
        jsonEncode({
          'id': 'legacy-drawing',
          'savedAt': DateTime(2024).toIso8601String(),
          'canvasWidth': 100,
          'canvasHeight': 100,
          'strokes': [],
        }),
      ]);
      final legacyDrawings = await DrawingGalleryStore.load(
        profileId: ProfileStore.defaultProfileId,
      );
      expect(legacyDrawings.single.profileId, ProfileStore.defaultProfileId);
      expect(await DrawingGalleryStore.load(profileId: teacherId), isEmpty);
    },
  );

  testWidgets('gallery artwork opens as a read-only preview', (tester) async {
    await DrawingGalleryStore.save(
      canvasSize: const Size(100, 100),
      strokes: [
        DrawingStroke(
          color: Colors.deepPurple,
          width: 5,
          points: const [Offset(10, 10), Offset(80, 80)],
        ),
      ],
    );
    await _pumpHobbyHuntApp(tester);
    await tester.tap(find.byTooltip('My Gallery'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(SavedGalleryItemTile).first);
    await tester.pumpAndSettle();
    expect(find.byType(ArtworkViewerPage), findsOneWidget);
    expect(find.text('Drawing'), findsNWidgets(2));
    expect(
      find.text('Read-only preview. Your current canvas is unchanged.'),
      findsOneWidget,
    );
  });

  test('saved artwork exports as PNG image bytes', () async {
    await DrawingGalleryStore.save(
      canvasSize: const Size(100, 100),
      strokes: [
        DrawingStroke(
          color: Colors.deepPurple,
          width: 5,
          points: const [Offset(10, 10), Offset(80, 80)],
        ),
      ],
    );
    final item = (await MyGalleryStore.load()).single;
    final png = await ArtworkImageExporter.toPng(item);

    expect(png.take(8), const [137, 80, 78, 71, 13, 10, 26, 10]);
    expect(png.length, greaterThan(8));
  });

  testWidgets('progress page shows completed activities, saved artworks and quiz results',
      (tester) async {
    final drawing = await DrawingGalleryStore.save(
      canvasSize: const Size(100, 100),
      strokes: [
        DrawingStroke(
          color: Colors.deepPurple,
          width: 5,
          points: const [Offset(10, 10), Offset(80, 80)],
        ),
      ],
    );
    await DrawingGalleryStore.saveReflection(
      profileId: ProfileStore.defaultProfileId,
      drawingId: drawing.id,
      feeling: 'Happy',
      enjoyment: 'Loved it',
    );

    await _pumpHobbyHuntApp(tester);
    await tester.tap(find.byTooltip('Progress'));
    await tester.pumpAndSettle();

    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('Your progress'), findsOneWidget);
    expect(find.text('Completed activities: 1'), findsOneWidget);
    expect(find.text('Saved artworks: 1'), findsOneWidget);
    expect(find.text('Quiz results: 1'), findsOneWidget);
    expect(find.text('Latest quiz result: Felt Happy; Loved it'), findsOneWidget);
  });

  testWidgets('teacher can try a full hobby flow in a separate profile', (
    tester,
  ) async {
    await _pumpHobbyHuntApp(tester);
    final tryButton = find.byKey(const ValueKey('teacher-try-button'));
    await tester.ensureVisible(tryButton);
    await tester.pumpAndSettle();
    await tester.tap(tryButton);
    await tester.pumpAndSettle();

    expect(find.text('Welcome, Teacher!'), findsOneWidget);
    expect(
      find.text('1. Open a hobby: Drawing, Mandala Art, or Makeup Artist.'),
      findsWidgets,
    );
    await tester.tap(find.text('Start trying'));
    await tester.pumpAndSettle();
    expect(find.text('Teacher quick start'), findsOneWidget);
    expect(find.byKey(const ValueKey('switch-to-me-button')), findsOneWidget);

    await _tapActivity(tester, 'Start drawing');
    await _skipMoodCheckIn(tester);
    await tester.ensureVisible(find.text('Start new drawing'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start new drawing'));
    await tester.pumpAndSettle();
    await _skipMoodCheckIn(tester);

    final canvas = find.byKey(const ValueKey('drawing-canvas'));
    final center = tester.getCenter(canvas);
    final gesture = await tester.startGesture(
      center,
      kind: PointerDeviceKind.mouse,
    );
    await gesture.moveTo(center + const Offset(40, 25));
    await gesture.up();
    await tester.pump();

    await tester.ensureVisible(find.text('Save drawing'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save drawing'));
    await tester.pumpAndSettle();
    expect(find.text('A quick drawing check-in'), findsOneWidget);
    await tester.ensureVisible(find.text('Relaxed'));
    await tester.tap(find.text('Relaxed'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Yes, I did!'));
    await tester.tap(find.text('Yes, I did!'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save reflection'));
    await tester.pumpAndSettle();
    expect(find.text('Activity Completed'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    final teacher = (await ProfileStore.loadSession()).activeProfile;
    expect(teacher.name, 'Teacher');
    final teacherDrawings = await DrawingGalleryStore.load(profileId: teacher.id);
    expect(teacherDrawings, hasLength(1));
    expect(teacherDrawings.first.feeling, 'Relaxed');
    expect(await DrawingGalleryStore.load(), isEmpty);
  });

  testWidgets('saved work survives app restart and starting new activities', (
    tester,
  ) async {
    final drawing = await DrawingGalleryStore.save(
      canvasSize: const Size(100, 100),
      strokes: [
        DrawingStroke(
          color: Colors.deepPurple,
          width: 5,
          points: const [Offset(10, 10), Offset(80, 80)],
        ),
      ],
    );
    await DrawingGalleryStore.saveReflection(
      profileId: ProfileStore.defaultProfileId,
      drawingId: drawing.id,
      feeling: 'Happy',
      enjoyment: 'Loved it',
    );
    final mandala = await MandalaGalleryStore.save(
      design: const MandalaDesign('Lotus', [8, 12, 16]),
      coloredPetals: [
        List<Color?>.filled(8, Colors.pink),
        List<Color?>.filled(12, null),
        List<Color?>.filled(16, null),
      ],
      centerColor: Colors.amber,
    );
    await MandalaGalleryStore.saveReflection(
      profileId: ProfileStore.defaultProfileId,
      mandalaId: mandala.id,
      colorMood: 'Bright',
      relaxation: 'Very relaxed',
      enjoyment: 'Loved it',
    );
    final look = await MakeupGalleryStore.save(
      lipstick: Colors.pink,
      eyeshadow: Colors.deepPurple,
      blush: Colors.orange,
    );
    await MakeupGalleryStore.saveReflection(
      profileId: ProfileStore.defaultProfileId,
      lookId: look.id,
      enjoyment: 'Loved it',
      ease: 'Easy',
    );

    await _pumpHobbyHuntApp(tester);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await _pumpHobbyHuntApp(tester);

    await tester.tap(find.byTooltip('My Gallery'));
    await tester.pumpAndSettle();
    expect(find.byType(SavedGalleryItemTile), findsNWidgets(3));
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    await _tapActivity(tester, 'Start drawing');
    await _skipMoodCheckIn(tester);
    await tester.ensureVisible(find.text('Start new drawing'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start new drawing'));
    await tester.pumpAndSettle();
    await _skipMoodCheckIn(tester);
    await _leaveStudio(tester);
    await _leaveStudio(tester);

    await _tapActivity(tester, 'Color a mandala');
    await _skipMoodCheckIn(tester);
    await tester.ensureVisible(find.text('Start new mandala'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start new mandala'));
    await tester.pumpAndSettle();
    await _skipMoodCheckIn(tester);
    await _leaveStudio(tester);
    await _leaveStudio(tester);

    await _tapActivity(tester, 'Try a look');
    await _skipMoodCheckIn(tester);
    await tester.ensureVisible(find.text('Start new makeup'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start new makeup'));
    await tester.pumpAndSettle();
    await _skipMoodCheckIn(tester);
    await _leaveStudio(tester);
    await _leaveStudio(tester);

    final items = await MyGalleryStore.load();
    expect(items, hasLength(3));
    expect(items.map((item) => item.title).toSet(), {
      'Drawing',
      'Mandala Art',
      'Makeup Look',
    });
    expect((await DrawingGalleryStore.load()).single.feeling, 'Happy');
    expect((await MandalaGalleryStore.load()).single.colorMood, 'Bright');
    expect((await MakeupGalleryStore.load()).single.ease, 'Easy');
  });

  test('daily challenge rotates drawing, mandala and makeup designs by day', () {
    final today = DailyChallenge.forDate(DateTime(2026, 12, 29));
    final sameDay = DailyChallenge.forDate(DateTime(2026, 12, 29, 22, 30));
    final tomorrow = DailyChallenge.forDate(DateTime(2026, 12, 30));
    final yesterday = DailyChallenge.forDate(DateTime(2026, 12, 28));

    expect(today.dateKey, '2026-12-29');
    expect(sameDay.drawing.name, today.drawing.name);
    expect(sameDay.mandala.name, today.mandala.name);
    expect(sameDay.makeup.name, today.makeup.name);

    expect(tomorrow.drawing.name, isNot(today.drawing.name));
    expect(tomorrow.mandala.name, isNot(today.mandala.name));
    expect(tomorrow.makeup.name, isNot(today.makeup.name));
    expect(yesterday.drawing.name, isNot(today.drawing.name));
    expect(yesterday.mandala.name, isNot(today.mandala.name));
    expect(yesterday.makeup.name, isNot(today.makeup.name));

    final mandalaNames = DailyChallenge.mandalaDesigns
        .map((design) => design.name)
        .toSet();
    expect(mandalaNames.length, DailyChallenge.mandalaDesigns.length);
    expect(DailyChallenge.drawingThemes.length, greaterThanOrEqualTo(7));
    expect(DailyChallenge.makeupLooks.length, greaterThanOrEqualTo(7));
  });

  testWidgets('daily challenge shows today’s designs and keeps yesterday’s art',
      (tester) async {
    await DrawingGalleryStore.save(
      canvasSize: const Size(100, 100),
      strokes: [
        DrawingStroke(
          color: Colors.deepPurple,
          width: 5,
          points: const [Offset(10, 10), Offset(80, 80)],
        ),
      ],
    );
    final preferences = await SharedPreferences.getInstance();
    final records = preferences.getStringList(DrawingGalleryStore.storageKey)!;
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final encoded = jsonDecode(records.first) as Map<String, dynamic>;
    encoded['savedAt'] = yesterday.toIso8601String();
    await preferences.setStringList(
      DrawingGalleryStore.storageKey,
      [jsonEncode(encoded)],
    );

    final challenge = DailyChallenge.today();
    await _pumpHobbyHuntApp(tester);
    expect(find.byKey(const ValueKey('daily-challenge-card')), findsOneWidget);
    expect(find.text('Daily Challenge'), findsOneWidget);
    expect(
      find.text(
        'Drawing: ${challenge.drawing.name} — ${challenge.drawing.prompt}',
      ),
      findsOneWidget,
    );
    expect(find.text('Mandala: ${challenge.mandala.name}'), findsOneWidget);
    expect(find.text('Makeup: ${challenge.makeup.name}'), findsOneWidget);

    await _tapActivity(tester, 'Start drawing');
    await _skipMoodCheckIn(tester);
    expect(find.byKey(const ValueKey('daily-challenge-banner')), findsOneWidget);
    expect(find.text('Today’s drawing: ${challenge.drawing.name}'), findsOneWidget);

    await tester.tap(find.byTooltip('My Gallery'));
    await tester.pumpAndSettle();
    expect(find.byType(SavedGalleryItemTile), findsOneWidget);
    final savedDates = (await MyGalleryStore.load()).map(
      (item) => DateTime(
        item.savedAt.year,
        item.savedAt.month,
        item.savedAt.day,
      ),
    );
    expect(
      savedDates,
      contains(DateTime(yesterday.year, yesterday.month, yesterday.day)),
    );
  });

  testWidgets('full check: save, new drawing, teacher, old art, Ctrl+S, quizzes',
      (tester) async {
    await _pumpHobbyHuntApp(tester);

    // 1. Save my drawing and complete its quiz.
    await _tapActivity(tester, 'Start drawing');
    await _skipMoodCheckIn(tester);
    await _drawOnCanvas(tester);
    await _tapVisible(tester, 'Save drawing');
    await _completeQuiz(tester, const ['Relaxed', 'Yes, I did!']);
    var myDrawings = await DrawingGalleryStore.load();
    expect(myDrawings, hasLength(1));
    expect(myDrawings.first.feeling, 'Relaxed');
    expect(myDrawings.first.enjoyment, 'Yes, I did!');

    // 2. Start a new drawing; old canvas stays available; save with Ctrl+S.
    await _tapVisible(tester, 'Start new drawing');
    await _skipMoodCheckIn(tester);
    await _drawOnCanvas(tester);
    await _pressCtrlS(tester);
    await _skipDrawingReflection(tester);
    myDrawings = await DrawingGalleryStore.load();
    expect(myDrawings, hasLength(2));
    await _leaveStudio(tester);
    await _leaveStudio(tester);

    // 3. Open old artworks in My Gallery and read-only preview.
    await tester.ensureVisible(find.byTooltip('My Gallery'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('My Gallery'));
    await tester.pumpAndSettle();
    expect(find.byType(SavedGalleryItemTile), findsNWidgets(2));
    await tester.tap(find.byType(SavedGalleryItemTile).last);
    await tester.pumpAndSettle();
    expect(find.byType(ArtworkViewerPage), findsOneWidget);
    expect(
      find.text('Read-only preview. Your current canvas is unchanged.'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    // 4. Switch to Teacher, save artwork with Ctrl+S and complete quiz.
    await _tapKey(tester, const ValueKey('teacher-try-button'));
    expect(find.text('Welcome, Teacher!'), findsOneWidget);
    await _tapVisible(tester, 'Start trying');
    await _tapActivity(tester, 'Start drawing');
    await _skipMoodCheckIn(tester);
    await _drawOnCanvas(tester);
    await _pressCtrlS(tester);
    await _completeQuiz(tester, const ['Happy', 'Yes, I did!']);
    await _leaveStudio(tester);
    final teacher = (await ProfileStore.loadSession()).activeProfile;
    expect(teacher.name, 'Teacher');
    expect(
      await DrawingGalleryStore.load(profileId: teacher.id),
      hasLength(1),
    );

    // 5. Switch back to Me and verify my saved work is untouched.
    await _tapKey(tester, const ValueKey('switch-to-me-button'));
    expect(await DrawingGalleryStore.load(), hasLength(2));

    // 6. Complete mandala and makeup quizzes with Ctrl+S saves.
    await _tapActivity(tester, 'Color a mandala');
    await _skipMoodCheckIn(tester);
    final mandalaCanvas = tester.getRect(
      find.byKey(const ValueKey('mandala-canvas')),
    );
    await tester.tapAt(mandalaCanvas.center);
    await tester.pump();
    await _pressCtrlS(tester);
    await _completeQuiz(
      tester,
      const ['Bright', 'Very relaxed', 'Loved it'],
    );
    await _leaveStudio(tester);

    await _tapActivity(tester, 'Try a look');
    await _skipMoodCheckIn(tester);
    await _pressCtrlS(tester);
    await _completeQuiz(tester, const ['Yes!', 'Easy']);
    await _leaveStudio(tester);

    // 7. Restart the app and verify all work survived for both profiles.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await _pumpHobbyHuntApp(tester);
    await tester.tap(find.byTooltip('My Gallery'));
    await tester.pumpAndSettle();
    expect(find.byType(SavedGalleryItemTile), findsNWidgets(4));
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(await DrawingGalleryStore.load(), hasLength(2));
    expect(await MandalaGalleryStore.load(), hasLength(1));
    expect(await MakeupGalleryStore.load(), hasLength(1));
    expect(
      await DrawingGalleryStore.load(profileId: teacher.id),
      hasLength(1),
    );
  });

  testWidgets('six-question interest quizzes save answers per profile', (
    tester,
  ) async {
    await _pumpHobbyHuntApp(tester);
    await _tapKey(tester, const ValueKey('nav-quiz'));
    expect(find.byKey(const ValueKey('quiz-section')), findsOneWidget);
    expect(find.text('Quiz'), findsWidgets);
    expect(InterestQuizzes.all, hasLength(3));
    for (final quiz in InterestQuizzes.all) {
      expect(quiz.questions, hasLength(6));
    }

    await _tapKey(
      tester,
      const ValueKey('interest-quiz-Dream Room Designer'),
    );
    expect(find.text('1. Which room design do you like most?'), findsOneWidget);
    expect(
      find.text('6. How was your room designing experience?'),
      findsOneWidget,
    );
    var submitButton = tester.widget<FilledButton>(
      find.ancestor(
        of: find.text('Submit quiz'),
        matching: find.byType(FilledButton),
      ),
    );
    expect(submitButton.onPressed, isNull);

    for (final choice in const [
      'Cozy reading nook',
      'Soft bed by the window',
      'Pastel pink and cream',
      'Rose',
      'String lights and posters',
      'So fun and easy',
    ]) {
      await _tapVisible(tester, choice);
    }
    await _tapVisible(tester, 'Submit quiz');
    expect(find.text('Activity Completed'), findsOneWidget);
    expect(
      find.text('Your dream room ideas are saved! What a lovely space to imagine.'),
      findsOneWidget,
    );
    await _tapVisible(tester, 'Done');
    expect(find.text('Saved your 6 answers'), findsOneWidget);

    final me = (await ProfileStore.loadSession()).activeProfile;
    var meAnswers = await InterestQuizStore.load(profileId: me.id);
    expect(meAnswers, hasLength(1));
    expect(meAnswers.first.hobby, 'Dream Room Designer');
    expect(meAnswers.first.answers, hasLength(6));
    expect(meAnswers.first.answers.first, 'Cozy reading nook');

    // Teacher gets a separate quiz space with different answers.
    await _tapTab(tester, 'Home');
    await _tapKey(tester, const ValueKey('teacher-try-button'));
    await _tapVisible(tester, 'Start trying');
    await _tapTab(tester, 'Quiz');
    expect(await InterestQuizStore.load(), hasLength(1));
    await _tapKey(tester, const ValueKey('interest-quiz-Garden Creator'));
    expect(find.text('1. Which garden design do you like most?'), findsOneWidget);
    for (final choice in const [
      'Peaceful zen garden',
      'A small pond',
      'Soft lavender and white',
      'Lavender purple',
      'Fairy lights',
      'Calm and soothing',
    ]) {
      await _tapVisible(tester, choice);
    }
    await _tapVisible(tester, 'Submit quiz');
    expect(
      find.text('Your garden favourites are saved! Your garden sounds wonderful.'),
      findsOneWidget,
    );
    await _tapVisible(tester, 'Done');

    final teacher = (await ProfileStore.loadSession()).activeProfile;
    expect(teacher.name, 'Teacher');
    var teacherAnswers = await InterestQuizStore.load(profileId: teacher.id);
    expect(teacherAnswers, hasLength(1));
    expect(teacherAnswers.first.hobby, 'Garden Creator');
    expect(teacherAnswers.first.answers.first, 'Peaceful zen garden');
    meAnswers = await InterestQuizStore.load(profileId: me.id);
    expect(meAnswers, hasLength(1));
    expect(meAnswers.first.hobby, 'Dream Room Designer');

    await _tapKey(tester, const ValueKey('interest-quiz-Cute Pet Creator'));
    expect(find.text('1. Which pet design do you like most?'), findsOneWidget);
    for (final choice in const [
      'Fluffy kitten',
      'A bow or bandana',
      'Cream and caramel',
      'Sparkly blue',
      'Toys and a ball',
      'So fun and easy',
    ]) {
      await _tapVisible(tester, choice);
    }
    await _tapVisible(tester, 'Submit quiz');
    expect(
      find.text('Your cute pet answers are saved! Your pet is full of personality.'),
      findsOneWidget,
    );
    await _tapVisible(tester, 'Done');

    // Restart and confirm both profiles' quiz answers remain safe.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await _pumpHobbyHuntApp(tester);
    expect(await InterestQuizStore.load(profileId: me.id), hasLength(1));
    expect(await InterestQuizStore.load(profileId: teacher.id), hasLength(2));
    expect(
      (await InterestQuizStore.load(profileId: teacher.id))
          .map((answer) => answer.hobby)
          .toSet(),
      {'Garden Creator', 'Cute Pet Creator'},
    );
  });

  testWidgets('six pages: home, hobbies, gallery, journal, quiz, progress', (
    tester,
  ) async {
    await _pumpHobbyHuntApp(tester);
    final destinations = find.byType(NavigationDestination);
    expect(destinations, findsNWidgets(6));
    for (final label in const [
      'Home',
      'Hobbies',
      'Gallery',
      'Journal',
      'Quiz',
      'Progress',
    ]) {
      expect(
        find.descendant(of: destinations, matching: find.text(label)),
        findsOneWidget,
      );
    }

    await _tapTab(tester, 'Hobbies');
    expect(find.text('Hobbies'), findsWidgets);
    expect(find.text('Dream Room Designer'), findsOneWidget);
    expect(find.text('Garden Creator'), findsOneWidget);
    expect(find.text('Cute Pet Creator'), findsOneWidget);

    await _tapTab(tester, 'Gallery');
    expect(find.text('My Gallery'), findsOneWidget);
    await _tapTab(tester, 'Journal');
    expect(find.byKey(const ValueKey('journal-entry-card')), findsOneWidget);
    await _tapTab(tester, 'Quiz');
    expect(find.byKey(const ValueKey('quiz-section')), findsOneWidget);
    expect(find.text('Take quiz'), findsNWidgets(6));
    await _tapTab(tester, 'Progress');
    expect(find.text('Your progress'), findsOneWidget);
    for (final hobby in HobbyCatalog.all) {
      final card = find.byKey(ValueKey('progress-${hobby.name}'));
      await tester.ensureVisible(card);
      await tester.pumpAndSettle();
      expect(card, findsOneWidget);
    }
    await _tapTab(tester, 'Home');
    expect(find.text('My hobbies'), findsOneWidget);
    expect(find.text('7-day challenge'), findsWidgets);
  });

  testWidgets('drawing hobby flow: save, gallery, quiz, progress and journal', (
    tester,
  ) async {
    await _pumpHobbyHuntApp(tester);
    await _tapKey(tester, const ValueKey('nav-hobbies'));
    await _tapKey(tester, const ValueKey('starter-Drawing'));
    expect(find.byKey(const ValueKey('seven-day-plan-card')), findsOneWidget);
    expect(find.byKey(const ValueKey('starter-list-card')), findsOneWidget);
    await _tapKey(tester, const ValueKey('hobby-start-activity'));
    await _skipMoodCheckIn(tester);
    await _drawOnCanvas(tester);
    await _tapVisible(tester, 'Save drawing');
    await _completeQuiz(tester, const ['Relaxed', 'Yes, I did!']);
    await _leaveStudio(tester);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    await _tapTab(tester, 'Gallery');
    expect(find.byType(SavedGalleryItemTile), findsOneWidget);
    expect(find.text('Drawing'), findsWidgets);
    expect(find.byTooltip('Download'), findsOneWidget);

    await _tapTab(tester, 'Quiz');
    await _tapKey(tester, const ValueKey('interest-quiz-Drawing'));
    await _completeInterestQuiz(
      tester,
      const [
        'Cozy doodles',
        'Stars and skies',
        'Soft pastels',
        'Fine pencil',
        'Sparkles and dots',
        'So fun and easy',
      ],
    );
    expect(find.text('Saved your 6 answers'), findsWidgets);

    await _tapTab(tester, 'Progress');
    final drawingCard = find.byKey(const ValueKey('progress-Drawing'));
    expect(
      find.descendant(of: drawingCard, matching: find.text('Completed')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: drawingCard,
        matching: find.textContaining('Attended quizzes: 2'),
      ),
      findsOneWidget,
    );

    await _tapTab(tester, 'Journal');
    await tester.enterText(
      find.byKey(const ValueKey('journal-title')),
      'My first sketch',
    );
    await tester.enterText(
      find.byKey(const ValueKey('journal-note')),
      'I drew a starry night sky.',
    );
    await _tapKey(tester, const ValueKey('journal-save-button'));
    expect(find.text('My first sketch'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await _pumpHobbyHuntApp(tester);
    expect(await JournalStore.load(), hasLength(1));
    expect(await HobbyQuizAttemptStore.load(), hasLength(1));
  });

  testWidgets('cute pet creator saves to gallery, quiz and progress', (
    tester,
  ) async {
    await _pumpHobbyHuntApp(tester);
    await _tapKey(tester, const ValueKey('nav-hobbies'));
    await _tapKey(tester, const ValueKey('starter-Cute Pet Creator'));
    await _tapKey(tester, const ValueKey('hobby-start-activity'));
    expect(find.byKey(const ValueKey('scene-canvas')), findsOneWidget);
    final canvas = tester.getCenter(find.byKey(const ValueKey('scene-canvas')));
    await tester.tapAt(canvas);
    await tester.pumpAndSettle();
    expect(find.text('1 decoration placed'), findsOneWidget);

    await _tapVisible(tester, 'Save pet');
    await _completeInterestQuiz(
      tester,
      const [
        'Fluffy kitten',
        'A bow or bandana',
        'Cream and caramel',
        'Sparkly blue',
        'Toys and a ball',
        'So fun and easy',
      ],
    );
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    await _tapTab(tester, 'Gallery');
    expect(find.byType(SavedGalleryItemTile), findsOneWidget);
    expect(find.text('Cute Pet Creator'), findsWidgets);

    await _tapTab(tester, 'Progress');
    final petCard = find.byKey(const ValueKey('progress-Cute Pet Creator'));
    await tester.scrollUntilVisible(petCard, 300);
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: petCard, matching: find.text('Completed')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: petCard,
        matching: find.textContaining('Saved artworks: 1'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('starter lists and 7-day challenges for all six hobbies', (
    tester,
  ) async {
    expect(HobbyCatalog.all, hasLength(6));
    for (final hobby in HobbyCatalog.all) {
      expect(HobbyChallenges.forHobby(hobby.name), hasLength(7));
      expect(HobbyChallenges.starterFor(hobby.name).supplies, isNotEmpty);
      expect(HobbyChallenges.starterFor(hobby.name).steps, isNotEmpty);
      expect(
        HobbyQuizzes.byHobby(hobby.name).questions,
        hasLength(6),
      );
    }

    await _pumpHobbyHuntApp(tester);
    expect(find.byKey(const ValueKey('seven-day-challenge-section')), findsOneWidget);
    for (final hobby in HobbyCatalog.all) {
      expect(
        find.byKey(ValueKey('challenge-start-${hobby.name}')),
        findsOneWidget,
      );
    }

    await _tapTab(tester, 'Hobbies');
    await _tapKey(tester, const ValueKey('starter-Mandala Art'));
    expect(find.byKey(const ValueKey('seven-day-plan-card')), findsOneWidget);
    expect(find.byKey(const ValueKey('starter-list-card')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('challenge-Mandala Art-day-7')),
      findsOneWidget,
    );
    await _tapKey(tester, const ValueKey('challenge-Mandala Art-day-1'));
    expect((await SevenDayChallengeStore.load())['Mandala Art'], contains(1));

    await _tapKey(tester, const ValueKey('hobby-start-activity'));
    await _skipMoodCheckIn(tester);
    final canvas = tester.getRect(find.byKey(const ValueKey('mandala-canvas')));
    await tester.tapAt(canvas.center + Offset(0, -canvas.width * 0.27 * 0.46));
    await tester.pump();
    await _tapVisible(tester, 'Save mandala');
    await _completeQuiz(
      tester,
      const ['Bright', 'Very relaxed', 'Loved it'],
    );
    await _leaveStudio(tester);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    final progress = await SevenDayChallengeStore.load();
    expect(progress['Mandala Art'], contains(1));
    await _tapTab(tester, 'Progress');
    final mandalaCard = find.byKey(const ValueKey('progress-Mandala Art'));
    expect(
      find.descendant(
        of: mandalaCard,
        matching: find.textContaining('7-day challenge: 1/7 days'),
      ),
      findsOneWidget,
    );
  });
}
