import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:project_capstone_1/screens/list_product_screen.dart';
import 'package:provider/provider.dart';
import '../models/product_model.dart';
import '../providers/product_provider.dart';
import '../services/supabase_service.dart';

class ScanResultScreen extends StatefulWidget {
  final String imagePath;

  const ScanResultScreen({super.key, required this.imagePath});

  @override
  State<ScanResultScreen> createState() => _ScanResultScreenState();
}

class _ScanResultScreenState extends State<ScanResultScreen> {
  bool _isLoading = false;

  Color _getBackgroundColor(String grade) {
    switch (grade.toUpperCase()) {
      case 'A':
        return const Color.fromARGB(255, 44, 87, 45);
      case 'B':
        return const Color.fromARGB(255, 147, 202, 142);
      case 'C':
        return Colors.orange.shade200;
      case 'D':
        return const Color.fromARGB(255, 160, 71, 71);
      default:
        return Colors.grey.shade300;
    }
  }

  String _getNutriGradeImage(String grade) {
    switch (grade.toUpperCase()) {
      case 'A':
        return 'assets/images/nutri_grade_labels/A-nutri-grade.png';
      case 'B':
        return 'assets/images/nutri_grade_labels/B-nutri-grade.png';
      case 'C':
        return 'assets/images/nutri_grade_labels/C-nutri-grade.png';
      case 'D':
        return 'assets/images/nutri_grade_labels/D-nutri-grade.png';
      default:
        return 'assets/images/nutri_grade_labels/default.png';
    }
  }

  @override
  Widget build(BuildContext context) {
    final dummyProduct = Product(
      uid: FirebaseAuth.instance.currentUser!.uid,
      gula: 20,
      garam: 10,
      lemak: 5,
      protein: 14,
      serat: 0,
      kalori: 270,
      karbo: 0,
      nutriGrade: "B",
      imageUrl: widget.imagePath,
      scanDate: DateTime.now(),
      consumedDate: null,
    );

    final productProvider = Provider.of<ProductProvider>(context, listen: false);
    final bgColor = _getBackgroundColor(dummyProduct.nutriGrade);
    final nutriImage = _getNutriGradeImage(dummyProduct.nutriGrade);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text(
          'HASIL SCAN',
          style: TextStyle(
            color: Colors.white,
            letterSpacing: 1.2,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.black87,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.green))
          : SingleChildScrollView(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 6,
                          offset: const Offset(2, 3),
                        )
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            File(widget.imagePath),
                            height: 150,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 16),

                        
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Image.asset(
                              nutriImage,
                              height: 40,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "Scan date: ${dummyProduct.scanDate.toLocal().toString().split(' ')[0]}", // Hanya tanggal
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          "Nutrition Facts",
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildNutritionRow("Gula", dummyProduct.gula),
                        _buildNutritionRow("Garam", dummyProduct.garam),
                        _buildNutritionRow("Lemak jenuh", dummyProduct.lemak),
                        _buildNutritionRow("Protein", dummyProduct.protein),
                        _buildNutritionRow("Kalori", dummyProduct.kalori),
                        _buildNutritionRow("Karbo", dummyProduct.karbo),
                        _buildNutritionRow("Serat", dummyProduct.serat),

                        const SizedBox(height: 25),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            ElevatedButton(
                              onPressed: () => Navigator.pop(context),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blueAccent,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text("Back"),
                            ),
                            ElevatedButton(
                              onPressed: () async {
                                setState(() => _isLoading = true);
                                final supabaseService = SupabaseService();

                                // Upload ke Supabase
                                final imageUrl = await supabaseService.uploadImage(
                                  File(widget.imagePath),
                                );

                                if (imageUrl == null) {
                                  setState(() => _isLoading = false);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text("Upload gambar gagal!"),
                                    ),
                                  );
                                  return;
                                }

                                // Simpan ke Firebase
                                final product = Product(
                                  uid: FirebaseAuth.instance.currentUser!.uid,
                                  gula: dummyProduct.gula,
                                  garam: dummyProduct.garam,
                                  lemak: dummyProduct.lemak,
                                  protein: dummyProduct.protein,
                                  serat: dummyProduct.serat,
                                  kalori: dummyProduct.kalori,
                                  karbo: dummyProduct.karbo,
                                  nutriGrade: dummyProduct.nutriGrade,
                                  imageUrl: imageUrl,
                                  scanDate: dummyProduct.scanDate,
                                  consumedDate: dummyProduct.consumedDate,
                                );

                                await productProvider.addProduct(product);
                                setState(() => _isLoading = false);

                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content:
                                        Text("Produk berhasil ditambahkan!"),
                                  ),
                                );
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(builder: (_) => const ProductListScreen()),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text("Add"),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildNutritionRow(String label, double value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              color: Colors.black87,
            ),
          ),
          Text(
            value.toStringAsFixed(0),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
