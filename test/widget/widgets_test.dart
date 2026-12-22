import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:offline_lab/widgets/lab_button.dart';
import 'package:offline_lab/widgets/status_badge.dart';
import 'package:offline_lab/widgets/panel_card.dart';
import 'package:offline_lab/widgets/section_header.dart';
import 'package:offline_lab/widgets/info_row.dart';
import 'package:offline_lab/widgets/empty_state.dart';
import 'package:offline_lab/widgets/beta_badge.dart';

void main() {
  group('LabButton', () {
    testWidgets('should render with text', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LabButton(
              text: 'Test Button',
              onPressed: () {},
            ),
          ),
        ),
      );

      expect(find.text('Test Button'), findsOneWidget);
    });

    testWidgets('should be disabled when onPressed is null', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LabButton(
              text: 'Disabled',
              onPressed: null,
            ),
          ),
        ),
      );

      final button = tester.widget<MaterialButton>(find.byType(MaterialButton));
      expect(button.onPressed, isNull);
    });
  });

  group('StatusBadge', () {
    testWidgets('should render label', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatusBadge(
              label: 'ACTIVE',
              type: StatusType.running,
            ),
          ),
        ),
      );

      expect(find.text('ACTIVE'), findsOneWidget);
    });
  });

  group('PanelCard', () {
    testWidgets('should render with title', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PanelCard(
              title: 'Test Card',
              child: Text('Content'),
            ),
          ),
        ),
      );

      expect(find.text('Test Card'), findsOneWidget);
      expect(find.text('Content'), findsOneWidget);
    });
  });

  group('SectionHeader', () {
    testWidgets('should render title', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SectionHeader(title: 'Test Section'),
          ),
        ),
      );

      expect(find.text('Test Section'), findsOneWidget);
    });
  });

  group('InfoRow', () {
    testWidgets('should render label and value', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: InfoRow(label: 'Version', value: '1.0.0'),
          ),
        ),
      );

      expect(find.text('Version'), findsOneWidget);
      expect(find.text('1.0.0'), findsOneWidget);
    });
  });

  group('EmptyState', () {
    testWidgets('should render title and description', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EmptyState(
              icon: Icons.inbox,
              title: 'No Items',
              description: 'Add items to get started',
            ),
          ),
        ),
      );

      expect(find.text('No Items'), findsOneWidget);
      expect(find.text('Add items to get started'), findsOneWidget);
    });
  });

  group('BetaBadge', () {
    testWidgets('should render BETA text', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BetaBadge(type: BetaType.beta),
          ),
        ),
      );

      expect(find.text('BETA'), findsOneWidget);
    });
  });
}