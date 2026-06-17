import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sky_high/widgets/base/base_screen.dart';
import 'package:sky_high/widgets/base/loading_state_view.dart';
import 'package:sky_high/widgets/base/error_state_view.dart';
import 'package:sky_high/widgets/base/empty_state_view.dart';

void main() {
  group('BaseScreen Widget Tests', () {
    testWidgets('renders body in normal state', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: BaseScreen(
            body: Text('Normal Content'),
          ),
        ),
      );

      expect(find.text('Normal Content'), findsOneWidget);
      expect(find.byType(LoadingStateView), findsNothing);
      expect(find.byType(ErrorStateView), findsNothing);
      expect(find.byType(EmptyStateView), findsNothing);
    });

    testWidgets('renders loading state when isLoading is true', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: BaseScreen(
            isLoading: true,
            loadingMessage: 'Fetching data...',
            body: Text('Normal Content'),
          ),
        ),
      );

      expect(find.byType(LoadingStateView), findsOneWidget);
      expect(find.text('Fetching data...'), findsOneWidget);
      expect(find.text('Normal Content'), findsNothing);
    });

    testWidgets('renders error state when hasError is true', (WidgetTester tester) async {
      bool retryClicked = false;

      await tester.pumpWidget(
        MaterialApp(
          home: BaseScreen(
            hasError: true,
            errorTitle: 'Failed Connection',
            errorMessage: 'Please check your internet.',
            onRetry: () {
              retryClicked = true;
            },
            body: const Text('Normal Content'),
          ),
        ),
      );

      expect(find.byType(ErrorStateView), findsOneWidget);
      expect(find.text('Failed Connection'), findsOneWidget);
      expect(find.text('Please check your internet.'), findsOneWidget);
      expect(find.text('Normal Content'), findsNothing);

      // Tap the retry button
      await tester.tap(find.text('Try Again'));
      await tester.pump();

      expect(retryClicked, isTrue);
    });

    testWidgets('renders empty state when isEmpty is true', (WidgetTester tester) async {
      bool actionClicked = false;

      await tester.pumpWidget(
        MaterialApp(
          home: BaseScreen(
            isEmpty: true,
            emptyTitle: 'No Records',
            emptyMessage: 'Try adding a record.',
            emptyActionText: 'Add New Record',
            onEmptyAction: () {
              actionClicked = true;
            },
            body: const Text('Normal Content'),
          ),
        ),
      );

      expect(find.byType(EmptyStateView), findsOneWidget);
      expect(find.text('No Records'), findsOneWidget);
      expect(find.text('Try adding a record.'), findsOneWidget);
      expect(find.text('Normal Content'), findsNothing);

      // Tap empty view action button
      await tester.tap(find.text('Add New Record'));
      await tester.pump();

      expect(actionClicked, isTrue);
    });

    testWidgets('dismisses keyboard on tap outside input field', (WidgetTester tester) async {
      final FocusNode focusNode = FocusNode();

      await tester.pumpWidget(
        MaterialApp(
          home: BaseScreen(
            body: Column(
              children: [
                TextField(
                  focusNode: focusNode,
                  decoration: const InputDecoration(hintText: 'Enter text'),
                ),
                const Text('Outside Area'),
              ],
            ),
          ),
        ),
      );

      // Request focus
      focusNode.requestFocus();
      await tester.pump();
      expect(focusNode.hasFocus, isTrue);

      // Tap on the text widget (outside the input box)
      await tester.tap(find.text('Outside Area'));
      await tester.pump();

      // Focus should be dismissed
      expect(focusNode.hasFocus, isFalse);
    });

    testWidgets('triggers onRefresh pull callback', (WidgetTester tester) async {
      bool refreshCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: BaseScreen(
            onRefresh: () async {
              refreshCalled = true;
            },
            body: const Text('List Content'),
          ),
        ),
      );

      // Verify layout includes ScrollView and RefreshIndicator
      expect(find.byType(RefreshIndicator), findsOneWidget);

      // Simulate a pull-down gesture to trigger refresh
      await tester.drag(find.text('List Content'), const Offset(0.0, 300.0));
      await tester.pump(); // Start the animation
      await tester.pump(const Duration(seconds: 1)); // Wait for pull refresh to fire

      expect(refreshCalled, isTrue);
    });
  });
}
