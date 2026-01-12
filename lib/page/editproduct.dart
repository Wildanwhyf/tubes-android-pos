import 'package:flutter/material.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:pos/controller/productController.dart';

class EditProductPage extends StatefulWidget {
  final String productId;

  const EditProductPage({super.key, required this.productId});

  @override
  State<EditProductPage> createState() => _EditProductPageState();
}

class _EditProductPageState extends State<EditProductPage> {
  final _formKey = GlobalKey<FormState>();
  final productController controller = productController();

  final nameController = TextEditingController();
  final priceController = TextEditingController();

  PlatformFile? pickedFile;
  bool isUploadingImage = false;

  Map<String, dynamic>? product;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadProduct();
  }

  Future<void> loadProduct() async {
    final data = await controller.fetchProduct(widget.productId);

    nameController.text = data['productName'];
    priceController.text = data['productPrice'].toString();

    setState(() {
      product = data;
      isLoading = false;
    });
  }

  Future<void> pickImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
      withData: true,
    );

    if (result == null) {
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

    //Default image from database
    return Image.network(
      product!['productImage'],
      width: 160,
      height: 160,
      fit: BoxFit.cover,
    );
  }

  Future<void> handleUpdate() async {
    final error = await controller.updateProduct(
      productId: widget.productId,
      name: nameController.text,
      priceText: priceController.text,
      newImageFile: pickedFile,
      oldImageUrl: product!['productImage'],
    );

    if (error != null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading || product == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Product'),
        //Top Left Back Button
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),

    body: SingleChildScrollView(
    padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Fetch Product Image
              Center(
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () {
                        pickImage();
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(60),
                        child: buildProductImage(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Icon(Icons.edit, size: 20, color: Colors.black),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              const SizedBox(height: 24),
              //Product Name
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

              //Product Price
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

              //Bottom Button
              Row(
                //Back Button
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
                        if (!_formKey.currentState!.validate()) {
                          return;
                        }
                        await handleUpdate();
                      },
                      child: const Text('OK'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
