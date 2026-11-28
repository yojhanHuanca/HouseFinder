import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/core/widgets/property_image.dart';

void main() {
  testWidgets('shows a fallback while the remote property photo loads', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SizedBox(
          width: 320,
          height: 220,
          child: PropertyImage(
            path: 'https://images.example.invalid/property.jpg',
          ),
        ),
      ),
    );

    expect(find.text('Vista previa no disponible'), findsOneWidget);
  });
}
