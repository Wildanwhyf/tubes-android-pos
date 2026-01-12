import 'package:flutter/material.dart';
import 'package:pos/controller/keranjangController.dart';
import 'package:pos/model/keranjangModel.dart';

class Keranjangpage extends StatefulWidget {
  final List<CartItem> cart;

  const Keranjangpage({super.key, required this.cart});

  @override
  State<Keranjangpage> createState() => _KeranjangpageState();
}

class _KeranjangpageState extends State<Keranjangpage> {
  late KeranjangController controller;
  final paidController = TextEditingController();

  @override
  void initState() {
    super.initState();
    controller = KeranjangController(widget.cart);
  }

  Future<void> handleCheckout() async {
  if (controller.isCartEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Keranjang masih kosong')),
    );
    return;
  }

  final paidText = paidController.text.trim();

  if (paidText.isEmpty || int.tryParse(paidText) == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Masukkan nominal uang yang valid'),
      ),
    );
    return;
  }

  final paid = int.parse(paidText);
  final change = await controller.checkout(paid);

  if (change == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Uang tidak cukup')),
    );
    return;
  }

  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Berhasil'),
      content: Text('Kembalian: Rp $change'),
      actions: [
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
            Navigator.pop(context);
          },
          child: const Text('OK'),
        ),
      ],
    ),
  );
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Keranjang')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: widget.cart.length,
              itemBuilder: (_, i) {
                final item = widget.cart[i];
                return ListTile(
                  leading: Image.network(item.imageUrl, width: 40),
                  title: Text(item.name),
                  subtitle: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: () {
                          setState(() {
                            controller.decreaseItem(item);
                          });
                        },
                      ),
                      Text(
                        '${item.quantity}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () {
                          setState(() {
                            item.quantity++;
                          });
                        },
                      ),
                      const SizedBox(width: 8),
                      Text('x ${item.price}'),
                    ],
                  ),
                  trailing: Text('Rp ${item.subtotal}'),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  'Total: Rp ${controller.total}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextField(
                  controller: paidController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Uang Dibayar'),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: handleCheckout,
                  child: const Text('Checkout'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
