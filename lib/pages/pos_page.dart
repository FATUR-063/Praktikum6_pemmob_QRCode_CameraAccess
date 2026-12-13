import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/product_model.dart';
import '../providers/cart_provider.dart';
import 'scanner_page.dart';

class POSPage extends StatefulWidget {
  const POSPage({super.key});

  @override
  State<POSPage> createState() => _POSPageState();
}

class _POSPageState extends State<POSPage> {
  final currency =
      NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  Future<void> _openScanner() async {
    final code = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (context) => const ScannerPage()),
    );
    if (code != null && mounted) _processCode(code);
  }

  void _processCode(String code) {
    final product = storeProducts.where((p) => p.code == code).firstOrNull;

    if (product == null) {
      showDialog(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Produk Tidak Dikenal'),
          content: Text("Kode barang '$code' tidak ada di database."),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    context.read<CartProvider>().addProduct(product);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Berhasil menambah: ${product.name}')),
    );
  }

  void _confirmPayment(double total) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Konfirmasi Pembayaran'),
        content: Text(
          'Total belanja ${currency.format(total)}. Proses pembayaran?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<CartProvider>().clear();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Transaksi Berhasil!')),
              );
            },
            child: const Text('Ya'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('KasirKita'),
        actions: [
          IconButton(
            tooltip: 'Kosongkan keranjang',
            icon: const Icon(Icons.delete_outline),
            onPressed: cart.isEmpty ? null : () => cart.clear(),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            color: colors.primary,
            child: Column(
              children: [
                Text(
                  'Total Transaksi',
                  style: TextStyle(color: colors.onPrimary),
                ),
                Text(
                  currency.format(cart.totalTransaction),
                  style: TextStyle(
                    color: colors.onPrimary,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: cart.isEmpty
                ? const Center(child: Text('Keranjang kosong. Scan produk!'))
                : ListView.builder(
                    itemCount: cart.items.length,
                    itemBuilder: (context, index) {
                      final item = cart.items[index];
                      return Dismissible(
                        key: ValueKey(item.product.code),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (_) {
                          context
                              .read<CartProvider>()
                              .removeByCode(item.product.code);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${item.product.name} dihapus.'),
                            ),
                          );
                        },
                        child: ListTile(
                          leading: const Icon(Icons.shopping_bag),
                          title: Text('${item.quantity}x ${item.product.name}'),
                          subtitle: Text(
                            '${item.product.code} - ${currency.format(item.product.price)}',
                          ),
                          trailing: Text(
                            currency.format(item.subtotal),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openScanner,
        icon: const Icon(Icons.qr_code_scanner),
        label: const Text('Scan Produk'),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            height: 50,
            child: FilledButton.icon(
              onPressed: cart.isEmpty
                  ? null
                  : () => _confirmPayment(cart.totalTransaction),
              icon: const Icon(Icons.payments_outlined),
              label: const Text('Bayar Sekarang'),
            ),
          ),
        ),
      ),
    );
  }
}
