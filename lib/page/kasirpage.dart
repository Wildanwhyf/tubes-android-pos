import 'package:flutter/material.dart';
import 'package:pos/page/keranjangpage.dart';
import 'package:pos/controller/kasirController.dart';
import 'package:pos/page/loginpage.dart';

class KasirPage extends StatefulWidget {
  const KasirPage({super.key});

  @override
  State<KasirPage> createState() => _KasirPageState();
}

class _KasirPageState extends State<KasirPage> {
  final Keranjangcontroller controller = Keranjangcontroller();

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    await controller.fetchProducts();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kasir'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const LoginPage()),
              (route) => false, 
            );
          },
          ),
        ],
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
floatingActionButton: controller.cart.isEmpty
    ? null
    : SizedBox(
        height: 56,
        child: Material(
          color: Theme.of(context).colorScheme.primary,
          borderRadius: BorderRadius.circular(28),
          elevation: 8,
          child: InkWell(
            borderRadius: BorderRadius.circular(28),
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      Keranjangpage(cart: controller.cart),
                ),
              );
              setState(() {});
            },
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.shopping_cart, color: Colors.white),
                  const SizedBox(width: 12),
                  Text(
                    '${controller.cartCount} item',
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Rp ${controller.totalPrice}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),

      body: ListView.builder(
        itemCount: controller.products.length,
        itemBuilder: (_, i) {
          final p = controller.products[i];
          return ListTile(
            leading: Image.network(p['productImage'], width: 40),
            title: Text(p['productName']),
            subtitle: Text('Rp ${p['productPrice']}'),
            trailing: IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                setState(() {
                  controller.addToCart(p);
                });
              },
            ),
          );
        },
      ),
    );
  }
}
