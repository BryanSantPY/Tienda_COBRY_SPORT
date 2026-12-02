import 'package:flutter_test/flutter_test.dart';

import 'package:appcliente/main.dart';
import 'package:appcliente/models/carrito_model.dart';

void main() {
  testWidgets('COBRY Sport home screen smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(SportDeliveryApp(carrito: CarritoModel()));

    expect(find.text('COBRY Sport'), findsOneWidget);
    expect(find.text('Tu ritmo.\nTu lugar.'), findsOneWidget);
  });
}
