import 'package:flutter/material.dart';
import 'package:pos/page/addproduct.dart';
import 'package:pos/page/editproduct.dart';
import 'package:pos/page/historypage.dart';
import 'package:pos/page/loginpage.dart';
import 'package:pos/page/managekasir.dart';
import 'package:pos/controller/managerController.dart';

class Managerpage extends StatefulWidget {
  const Managerpage({super.key});
  @override
  State<Managerpage> createState() => _ManagerpageState();
}

class _ManagerpageState extends State<Managerpage> {
  final managerController controller = managerController();
  late Future<List<dynamic>> _productFuture;
  bool isSearching = false;
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _productFuture = controller.fetchProduct();
  }

  //Confirm Delete Dialog
  Future<void> confirmDelete(int productId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Produk'),
        content: const Text('Apakah kamu yakin ingin menghapus produk ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await controller.deleteProduct(productId);

     if (!mounted) return;
      setState(() {
        _productFuture = controller.fetchProduct();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product berhasil dihapus')),
      );

    }
  }


@override
  Widget build(BuildContext context) {
    return Scaffold(
    //Side Bar
  drawer: Drawer(
    child: Column(
      children: [
        // Header
        DrawerHeader(
          decoration: const BoxDecoration(
            color: Colors.blue,
          ),
          child: Align(
            alignment: Alignment.bottomLeft,
            child: Text(
              'Manager Menu',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
              ),
            ),
          ),
        ),

        // Product
        ListTile(
          leading: const Icon(Icons.inventory),
          title: const Text('Product'),
          onTap: () {
            Navigator.pop(context);
          },
        ),

        // Transaction History
        ListTile(
          leading: const Icon(Icons.receipt_long),
          title: const Text('Transaction History'),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const TransactionHistoryPage(),
              ),
            );
          },
        ),

        // Manage Kasir
        ListTile(
          leading: const Icon(Icons.people),
          title: const Text('Manage Kasir'),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ManageKasirPage(),
              ),
            );
          },
        ),

        const Spacer(),

        // Logout
        ListTile(
          leading: const Icon(Icons.logout, color: Colors.red),
          title: const Text('Logout'),
          onTap: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const LoginPage()),
              (route) => false,
            );
          },
        ),
      ],
    ),
  ),
      
      //Add Button (Pluss Button)
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final updated = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddProductPage(),
            ),
          );
          if (updated == true) {
          //Reload page (Re-fetch Product)
          setState(() {
            _productFuture = controller.fetchProduct();
          });
          }
          },
        shape: const CircleBorder(),
        backgroundColor: Colors.blue,
        elevation: 6,
        child: const Icon(
          Icons.add,
          size: 30,
          color: Colors.white,
        ),
      ),

      appBar: AppBar(
        title: isSearching
            ? TextField(
                controller: searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search product...',
                  border: InputBorder.none,
                ),
                onChanged: (value) {
                  setState(() {
                    _productFuture = controller.fetchProduct(search: value);
                  });
                },
              )
            : const Text('Product'),
        //Search Button
        actions: [
          IconButton(
            icon: Icon(isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                if (isSearching) {
                  searchController.clear();
                  _productFuture = controller.fetchProduct();
                }
                isSearching = !isSearching;
              });
            },
          ),
        ],
      ),

      body: FutureBuilder<List<dynamic>>(
        future: _productFuture,
        builder: (context, dataProduct) {
          if (dataProduct.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (dataProduct.hasError) {
            return const Center(child: Text('Terjadi kesalahan saat loading data produk'));
          }

          final items = dataProduct.data ?? [];

          if (items.isEmpty) {
            return const Center(child: Text('Data produk kosong'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = items[index];

              return Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    // Product Image
                    ClipRRect(
                      borderRadius: BorderRadius.circular(60),
                      child: Image.network(
                        item['productImage'],
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                      ),
                    ),

                    const SizedBox(width: 12),
                    // Name & Price
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['productName'],
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Price: ${item['productPrice']}',
                            style: TextStyle(
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Edit & Delete button
                    Row(
                      children: [
                        // Edit
                        TextButton(
                          onPressed: () async {
                            final updated = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => EditProductPage(
                                  productId: item['id'].toString(),
                                ),
                              ),
                            );

                            if (updated == true) {
                              setState(() {
                                _productFuture = controller.fetchProduct();
                              });

                                ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Product berhasil diupdate')),
                              );
                            }
                          },
                          child: const Text('Edit'),
                        ),

                        // Delete
                        TextButton(
                          onPressed: () {
                            confirmDelete(item['id']);
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.red,
                          ),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                                      
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
