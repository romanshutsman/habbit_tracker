import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habbit_tracker/presentation/screens/history_screen.dart';
import 'package:habbit_tracker/services/log_service.dart';

import 'hive_test_support.dart';

void main() {
  group('HistoryScreen', () {
    setUpAll(() async {
      await initHiveForTests();
    });

    setUp(() async {
      await resetHive();
    });

    Future<void> pumpHistory(WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: HistoryScreen())),
      );
      await tester.pump();
    }

    testWidgets('shows date filters from LogService', (tester) async {
      await pumpHistory(tester);

      for (final label in LogService.logDateFilters) {
        expect(find.text(label), findsOneWidget);
      }
    });

    testWidgets('shows table header and empty state', (tester) async {
      await pumpHistory(tester);

      expect(find.text('Habit'), findsOneWidget);
      expect(find.text('Event type'), findsOneWidget);
      expect(find.text('Status'), findsOneWidget);
      expect(find.text('Completed at'), findsOneWidget);
      expect(find.text('No history logs yet.'), findsOneWidget);
      expect(find.text('System log'), findsOneWidget);
    });

    testWidgets('tap each date filter updates selection', (tester) async {
      await pumpHistory(tester);

      for (final label in LogService.logDateFilters) {
        await tester.tap(find.text(label));
        await tester.pump();
        expect(find.text('Habit'), findsOneWidget);
      }
    });

    testWidgets('tap System log opens dialog; Cancel closes it', (tester) async {
      await pumpHistory(tester);

      await tester.tap(find.text('System log'));
      await tester.pumpAndSettle();

      expect(find.text('Add system log'), findsOneWidget);
      expect(find.text('Select habit'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(find.text('Add system log'), findsNothing);
      expect(find.text('No history logs yet.'), findsOneWidget);
    });
  });
}