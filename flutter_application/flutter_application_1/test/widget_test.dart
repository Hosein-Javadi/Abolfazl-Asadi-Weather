import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/data/iran_cities.dart';

void main() {
  test('فهرست شهرها فقط مربوط به ایران است', () {
    expect(iranCities.length, 155);
    expect(iranCities.map((city) => city.province).toSet().length, 31);
    expect(iranCities.first.name, 'تهران');
  });

  testWidgets('برنامه یک صفحه دارد و شهر با دراپ‌داون عوض می‌شود', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();

    final dropdown = find.byType(DropdownButtonFormField<IranCity>);

    expect(find.text('هواشناسی ایران'), findsOneWidget);
    expect(find.text('آب‌وهوای شهر تو'), findsOneWidget);
    expect(dropdown, findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    // فلش باید در سمت چپ فیلد RTL باشد.
    final arrow = find.byIcon(Icons.keyboard_arrow_down_rounded);
    expect(tester.getCenter(arrow).dx, lessThan(tester.getCenter(dropdown).dx));

    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('ری · تهران').last);
    await tester.pumpAndSettle();

    expect(find.text('ری · تهران'), findsOneWidget);
    expect(dropdown, findsOneWidget);
  });
}
