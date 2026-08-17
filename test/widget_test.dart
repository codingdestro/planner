import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:planner/app.dart';

void main() {
  testWidgets('App renders Planner screen with bottom navigation', (tester) async {
    await tester.pumpWidget(const PlannerApp());

    expect(find.text('Planner'), findsWidgets);
    expect(find.text('Review project plan'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Log'), findsOneWidget);
    expect(find.text('Stats'), findsOneWidget);
  });

  testWidgets('Navigating to Log screen works', (tester) async {
    await tester.pumpWidget(const PlannerApp());

    await tester.tap(find.text('Log'));
    await tester.pumpAndSettle();

    expect(find.text('This Week'), findsOneWidget);
    expect(find.text('No activity yet'), findsOneWidget);
  });

  testWidgets('Completing a task syncs it to the Log screen', (tester) async {
    await tester.pumpWidget(const PlannerApp());

    await tester.tap(find.byTooltip('Mark as complete').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Log'));
    await tester.pumpAndSettle();

    expect(find.text('Review project plan'), findsOneWidget);
    expect(find.text('No activity yet'), findsNothing);
  });

  testWidgets('Navigating to Stats screen works', (tester) async {
    await tester.pumpWidget(const PlannerApp());

    await tester.tap(find.text('Stats'));
    await tester.pumpAndSettle();

    expect(find.text('Stats'), findsWidgets);
    expect(find.textContaining('day streak'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
  });

  testWidgets('Opening new task form works', (tester) async {
    await tester.pumpWidget(const PlannerApp());

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.text('New Task'), findsOneWidget);
    expect(find.text('Title'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
  });

  testWidgets('Creating a task adds it to the planner', (tester) async {
    await tester.pumpWidget(const PlannerApp());

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Ship the beta');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Ship the beta'), findsOneWidget);
  });
}
