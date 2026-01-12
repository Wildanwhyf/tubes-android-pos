import 'package:flutter/material.dart';
import 'package:pos/controller/historydetailController.dart';

class HistoryDetailPage extends StatelessWidget {
  final int salesId;

  const HistoryDetailPage({super.key, required this.salesId});

  @override
  Widget build(BuildContext context) {
    final HistoryDetailController controller =
        HistoryDetailController();

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Transaksi')),
      body: FutureBuilder<List<dynamic>>(
        future: controller.fetchSalesDetail(salesId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                snapshot.error.toString(),
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Tidak ada produk'));
          }

          final items = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final product = item['product'];

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    radius: 28,
                    backgroundImage:
                        NetworkImage(product['productImage']),
                  ),
                  title: Text(
                    product['productName'],
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Harga: Rp ${product['productPrice']}'),
                      Text('Qty: ${item['quantity']}'),
                      Text('Subtotal: Rp ${item['subtotal']}'),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
