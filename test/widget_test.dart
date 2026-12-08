import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:madrasa_soffa/features/dashboard/presentation/widgets/admin_stat_card.dart';

void main() {
  testWidgets('AdminStatCard renders title, subtitle, value, and icon correctly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AdminStatCard(
            title: 'Total Students',
            subtitle: 'Enrolled this year',
            value: '150',
            icon: Icons.people,
            accentColor: Colors.blue,
          ),
        ),
      ),
    );

    expect(find.text('Total Students'), findsOneWidget);
    expect(find.text('Enrolled this year'), findsOneWidget);
    expect(find.text('150'), findsOneWidget);
    expect(find.byIcon(Icons.people), findsOneWidget);
  });
}
