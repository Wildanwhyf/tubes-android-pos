import 'package:flutter/material.dart';
import 'package:pos/page/historypage.dart';
import 'package:pos/page/loginpage.dart';
import 'package:pos/page/managerpage.dart';
import 'package:pos/page/addkasir.dart';
import 'package:pos/controller/managekasirController.dart';



class ManageKasirPage extends StatefulWidget {
  const ManageKasirPage({super.key});
  @override
  State<ManageKasirPage> createState() => _ManageKasirPageState();
}

class _ManageKasirPageState extends State<ManageKasirPage> {
  final managekasirController controller = managekasirController();
  late Future<List<dynamic>> _accountFuture;
  bool isSearching = false;
  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _accountFuture = controller.fetchAccount();
  }

  //Confirm Delete Dialog
  Future<void> confirmDelete(int accountId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Account'),
        content: const Text('Apakah kamu yakin ingin menghapus akun ini?'),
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
      await controller.deleteAccount(accountId);
    }
    if (!mounted) return;

      setState(() {
        _accountFuture = controller.fetchAccount();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Account berhasil dihapus')),
      );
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
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const Managerpage(),
              ),
            );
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
            Navigator.pop(context);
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
              builder: (_) => AddKasirPage(),
            ),
          );
            if (updated == true) {
            //Reload page (Re-fetch Account)
            setState(() {
              _accountFuture = controller.fetchAccount();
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
                  hintText: 'Search Account...',
                  border: InputBorder.none,
                ),
                onChanged: (value) {
                  setState(() {
                    _accountFuture = controller.fetchAccount(search: value);
                  });
                },
              )
            : const Text('Manage Kasir'),
        //Search Button
        actions: [
          IconButton(
            icon: Icon(isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                if (isSearching) {
                  searchController.clear();
                  _accountFuture = controller.fetchAccount();
                }
                isSearching = !isSearching;
              });
            },
          ),
        ],
      ),

      body: FutureBuilder<List<dynamic>>(
        future: _accountFuture,
        builder: (context, dataAccount) {
          if (dataAccount.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (dataAccount.hasError) {
            return const Center(child: Text('Terjadi kesalahan saat loading data akun'));
          }

          final items = dataAccount.data ?? [];

          if (items.isEmpty) {
            return const Center(child: Text('Data akun kosong'));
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
                    // Name & Password
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['name'],
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'password: ${item['password']}',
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
