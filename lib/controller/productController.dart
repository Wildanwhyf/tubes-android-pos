import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:file_picker/file_picker.dart';

class productController {
  final supabase = Supabase.instance.client;

  Future<Map<String, dynamic>> fetchProduct(String id) async {
    final data = await supabase.from('product').select().eq('id', id).single();

    return data;
  }

  Future<String?> uploadProductImage(PlatformFile file) async {
    final fileName =
        'product_${DateTime.now().millisecondsSinceEpoch}.${file.extension}';

    try {
      if (kIsWeb) {
        await supabase.storage
            .from('productimg')
            .uploadBinary(fileName, file.bytes!);
      } else {
        await supabase.storage
            .from('productimg')
            .upload(fileName, File(file.path!));
      }

      final publicUrl = supabase.storage
          .from('productimg')
          .getPublicUrl(fileName);

      return publicUrl;
    } catch (e) {
      debugPrint('Terjadi error: $e');
      return null;
    }
  }

Future<String?> addProduct({
  required String name,
  required String priceText,
  required PlatformFile? imageFile,
}) async {
    if (imageFile == null) {
    return 'Gambar wajib diisi';
  }
  
  final imageUrl = await uploadProductImage(imageFile);
  if (imageUrl == null) {
    return 'Gagal upload gambar';
  }

final price = int.tryParse(priceText);
  try {
    await supabase.from('product').insert({
      'productName': name.trim(),
      'productPrice': price,
      'productImage': imageUrl,
    });
    return null;
  } catch (e) {
    return 'Gagal menambah produk: $e';
  }
}


  // ================= UPDATE PRODUCT =================
  Future<String?> updateProduct({
    required String productId,
    required String name,
    required String priceText,
    PlatformFile? newImageFile,
    required String oldImageUrl,
  }) async {
    if (name.trim().isEmpty || priceText.trim().isEmpty) {
      return 'Nama dan harga tidak boleh kosong';
    }

    final price = int.tryParse(priceText);
    if (price == null) {
      return 'Harga harus berupa angka';
    }

    String imageUrl = oldImageUrl;

    if (newImageFile != null) {
      final uploadedUrl = await uploadProductImage(newImageFile);
      if (uploadedUrl == null) {
        return 'Gagal upload gambar baru';
      }
      imageUrl = uploadedUrl;
    }

    try {
      await supabase
          .from('product')
          .update({
            'productName': name.trim(),
            'productPrice': price,
            'productImage': imageUrl,
          })
          .eq('id', productId);

      return null;
    } catch (e) {
      return 'Gagal update produk: $e';
    }
  }
}
