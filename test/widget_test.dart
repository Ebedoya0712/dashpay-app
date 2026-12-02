import 'package:dashpay_app/pages/customer/customer_shell_page.dart';
import 'package:dashpay_app/pages/customer/merchant_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('CustomerShellPage renders home and updates cart badge',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: CustomerShellPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Saldo DashCoins:'), findsOneWidget);
    expect(find.text('Productos disponibles:'), findsOneWidget);
    expect(find.text('Refresco Coca Cola'), findsOneWidget);
    expect(find.text('Doritos'), findsAtLeastNWidgets(1));

    final addBtn = find.byIcon(Icons.add).first;
    await tester.ensureVisible(addBtn);
    await tester.pumpAndSettle();
    await tester.tap(addBtn);
    await tester.pump();

    // Cantidad en tarjeta (1) + badge del carrito en el menú (1).
    expect(find.text('1'), findsAtLeastNWidgets(2));
  });

  testWidgets('MerchantDetailPage renders Comercio, Sede pill, products and bottom bar',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: MerchantDetailPage(merchantName: 'Farmatodo'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Comercio:'), findsOneWidget);
    expect(find.textContaining('Farmatodo'), findsOneWidget);
    expect(find.textContaining('Sede:'), findsOneWidget);
    expect(find.textContaining('Chacaito'), findsAtLeastNWidgets(1));
    expect(find.text('Refresco Coca Cola'), findsOneWidget);
    expect(find.text('Doritos'), findsAtLeastNWidgets(1));

    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pump();
    expect(find.text('1'), findsAtLeastNWidgets(2));

    // Cambiar sede desde el select liquid glass.
    await tester.tap(find.textContaining('Chacaito').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Las Mercedes').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Las Mercedes'), findsAtLeastNWidgets(1));

    // Filtrar productos con el buscador.
    await tester.enterText(find.byType(TextField), 'Doritos');
    await tester.pump();
    expect(find.text('Doritos'), findsAtLeastNWidgets(1));
    expect(find.text('Refresco Coca Cola'), findsNothing);
  });
}
