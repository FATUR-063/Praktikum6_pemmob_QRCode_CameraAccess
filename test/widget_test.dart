import 'package:flutter_test/flutter_test.dart';
import 'package:kasir_kita/main.dart';
import 'package:kasir_kita/models/product_model.dart';
import 'package:kasir_kita/providers/cart_provider.dart';

void main() {
  test('CartProvider menambah Qty jika produk sama dipindai ulang', () {
    final cart = CartProvider();
    final roti = storeProducts[1]; // Roti Coklat, Rp 12.000

    cart.addProduct(roti);
    cart.addProduct(roti);

    expect(cart.items.length, 1);
    expect(cart.items.first.quantity, 2);
    expect(cart.items.first.subtotal, 24000);
    expect(cart.totalTransaction, 24000);
  });

  test('CartProvider menghapus item per kode dan mengosongkan keranjang', () {
    final cart = CartProvider();
    cart.addProduct(storeProducts[0]); // 5000
    cart.addProduct(storeProducts[3]); // 8500

    cart.removeByCode('BRG-001');
    expect(cart.items.length, 1);
    expect(cart.totalTransaction, 8500);

    cart.clear();
    expect(cart.isEmpty, isTrue);
    expect(cart.totalTransaction, 0);
  });

  testWidgets('MainMenu menampilkan tombol kasir dan katalog', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Masuk ke Mesin Kasir'), findsOneWidget);
    expect(find.text('Lihat Katalog (Sumber QR)'), findsOneWidget);
  });
}
