import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_passport/models/country.dart';
import 'package:world_passport/screens/login_page.dart';

void main() {
  test('Country.fromJson reads fields and handles missing data', () {
    final country = Country.fromJson({
      'alpha2Code': 'EG', 'name': 'Egypt', 'capital': 'Cairo',
      'languages': [{'name': 'Arabic'}],
    });
    expect(country.code, 'EG');
    expect(country.name, 'Egypt');
    expect(country.capital, 'Cairo');
    expect(country.names('languages'), 'Arabic');
    expect(country.region, 'Unknown');
    expect(country.flag, '');
  });

  testWidgets('Login validates an empty form', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));
    await tester.ensureVisible(find.text('Start Exploring'));
    await tester.tap(find.text('Start Exploring'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email'), findsOneWidget);
    expect(find.text('Minimum 6 characters'), findsOneWidget);
  });
}
