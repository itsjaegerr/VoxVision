import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voxvision_ai/app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('starts with a useful sample scene and demo status', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: VoxVisionApp()));
    await tester.pumpAndSettle();

    expect(find.text('VoxVision AI'), findsOneWidget);
    expect(find.text('DEMO'), findsOneWidget);
    expect(find.text('How a volcano erupts'), findsOneWidget);
    expect(find.textContaining('not enabled in demo mode'), findsOneWidget);
  });

  testWidgets('accepts a prompt and updates the current scene', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: VoxVisionApp()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Explain the water cycle');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();

    expect(find.text('The water cycle'), findsOneWidget);
  });

  testWidgets('keeps a prompt and scene after the app restarts', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: VoxVisionApp()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Explain photosynthesis');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pumpAndSettle();
    expect(find.text('Photosynthesis'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const ProviderScope(child: VoxVisionApp()));
    await tester.pumpAndSettle();

    expect(find.text('Photosynthesis'), findsOneWidget);
    expect(find.textContaining('Created a local demo scene'), findsOneWidget);
  });

  testWidgets('renames a session', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: VoxVisionApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.bookmarks_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Rename session'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'My renamed session');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('My renamed session'), findsOneWidget);
  });
}
