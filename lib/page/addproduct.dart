import 'package:flutter/material.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:pos/controller/productController.dart';

class AddProductPage extends StatefulWidget {
  const AddProductPage({super.key});

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  final _formKey = GlobalKey<FormState>();
  final productController controller = productController();
  final nameController = TextEditingController();
  final priceController = TextEditingController();

  PlatformFile? pickedFile;

  Future<void> addProduct() async {
    final error = await controller.addProduct(
      name: nameController.text,
      priceText: priceController.text,
      imageFile: pickedFile,
    );

    if (error != null) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  Future<void> pickImage() async {
    print("PICK IMAGE");
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
      withData: true,
    );

    if (result == null) {
      print("No Image Picked");
      return;
    }

    setState(() {
      pickedFile = result.files.first;
    });

    debugPrint('Picked file: ${pickedFile!.name}');
  }

  //Image Preview
  Widget buildProductImage() {
    if (pickedFile != null) {
      //Web Debug
      if (kIsWeb) {
        return Image.memory(
          pickedFile!.bytes!,
          width: 160,
          height: 160,
          fit: BoxFit.cover,
        );
      }

      //Android
      return Image.file(
        File(pickedFile!.path!),
        width: 160,
        height: 160,
        fit: BoxFit.cover,
      );
    }

    //Placeholder Image
    return Container(
      width: 160,
      height: 160,
      color: Colors.grey[300],
      child: const Icon(Icons.add_a_photo, size: 40),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Product'),
        //Top Left Back Button
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // IMAGE
                    Center(
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: pickImage,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(60),
                              child: buildProductImage(),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Icon(Icons.edit, size: 20),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // PRODUCT NAME
                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Product Name',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Nama produk tidak boleh kosong';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    // PRODUCT PRICE
                    TextFormField(
                      controller: priceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'New Price',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Harga tidak boleh kosong';
                        }
                        final price = int.tryParse(value);
                        if (price == null) {
                          return 'Harga harus berupa angka';
                        }
                        if (price <= 0) {
                          return 'Harga harus lebih dari 0';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Back'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      if (!_formKey.currentState!.validate()) return;

                      final error = await controller.addProduct(
                        name: nameController.text,
                        priceText: priceController.text,
                        imageFile: pickedFile,
                      );

                      if (error != null) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text(error)));
                        return;
                      }

                      if (!mounted) return;
                      Navigator.pop(context, true);
                    },
                    child: const Text('OK'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
