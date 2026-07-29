import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../database/database_helper.dart';
import '../models/analysis_result.dart';
import '../models/health_profile.dart';
import '../models/product.dart';
import '../services/personal_analysis_service.dart';
import 'analysis_screen.dart';
import '../widgets/personal_analysis_result_card.dart';

class ProductResultScreen extends StatelessWidget {
  final Product product;

  const ProductResultScreen({super.key, required this.product});

  Future<AnalysisResult> _loadPersonalAnalysis() async {
    final HealthProfile? profile = await DatabaseHelper.instance
        .getHealthProfile();

    if (profile == null) {
      return const AnalysisResult(
        warnings: [
          'Kişisel analiz yapılabilmesi için önce sağlık profilinizi oluşturun.',
        ],
        riskLevel: RiskLevel.unknown,
        riskCount: 0,
        safetyScore: 0,
      );
    }

    final PersonalAnalysisService analysisService = PersonalAnalysisService();

    return analysisService.analyze(product: product, profile: profile);
  }

  void _openLabelScanner(BuildContext context, ImageSource source) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return AnalysisScreen(
            initialSource: source,
            mode: AnalysisMode.personal,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String ingredientsText = product.ingredientsText.trim();

    final bool hasIngredients =
        ingredientsText.isNotEmpty &&
        ingredientsText.toLowerCase() != 'içindekiler bilgisi bulunamadı' &&
        ingredientsText.toLowerCase() != 'bilgi bulunamadı';

    final String imageUrl = product.imageUrl.trim();
    final bool hasProductImage = imageUrl.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F7),
      appBar: AppBar(title: const Text('Ürün Bilgileri'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.green.shade100),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: hasProductImage
                      ? Image.network(
                          imageUrl,
                          fit: BoxFit.contain,
                          loadingBuilder:
                              (
                                BuildContext context,
                                Widget child,
                                ImageChunkEvent? loadingProgress,
                              ) {
                                if (loadingProgress == null) {
                                  return child;
                                }

                                return const Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 3,
                                  ),
                                );
                              },
                          errorBuilder:
                              (
                                BuildContext context,
                                Object error,
                                StackTrace? stackTrace,
                              ) {
                                return const _ProductImagePlaceholder();
                              },
                        )
                      : const _ProductImagePlaceholder(),
                ),
                const SizedBox(height: 18),
                Text(
                  product.productName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  product.brand,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _ProductInformationCard(
            icon: Icons.business_outlined,
            title: 'Marka',
            value: product.brand,
          ),
          const SizedBox(height: 14),
          if (hasIngredients)
            _ProductInformationCard(
              icon: Icons.receipt_long_outlined,
              title: 'İçindekiler',
              value: ingredientsText,
            )
          else
            _MissingIngredientsCard(
              onCameraPressed: () {
                _openLabelScanner(context, ImageSource.camera);
              },
              onGalleryPressed: () {
                _openLabelScanner(context, ImageSource.gallery);
              },
            ),
          const SizedBox(height: 20),
          FutureBuilder<AnalysisResult>(
            future: _loadPersonalAnalysis(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const _PersonalAnalysisLoadingCard();
              }

              if (snapshot.hasError) {
                return _PersonalAnalysisErrorCard(
                  message: snapshot.error.toString(),
                );
              }

              final AnalysisResult result =
                  snapshot.data ??
                  const AnalysisResult(
                    warnings: ['Ürün analizi için gerekli veriler alınamadı.'],
                    riskLevel: RiskLevel.unknown,
                    riskCount: 0,
                    safetyScore: 0,
                  );

              return PersonalAnalysisResultCard(result: result);
            },
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8E1),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.orange.shade100),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, color: Colors.orange),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Bu ekranda Open Food Facts servisinden alınan '
                    'temel ürün bilgileri gösterilmektedir. '
                    'Kişisel analiz, kayıtlı sağlık profiliniz '
                    'kullanılarak otomatik olarak yapılmaktadır.',
                    style: TextStyle(fontSize: 14, height: 1.5),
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

class _ProductImagePlaceholder extends StatelessWidget {
  const _ProductImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Icon(Icons.inventory_2_outlined, size: 52, color: Colors.green),
    );
  }
}

class _ProductInformationCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _ProductInformationCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final String displayedValue = value.trim().isEmpty
        ? 'Bilgi bulunamadı.'
        : value;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFFE8F5E9),
            child: Icon(icon, color: Colors.green),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  displayedValue,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.5,
                    color: Colors.grey.shade700,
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

class _MissingIngredientsCard extends StatelessWidget {
  final VoidCallback onCameraPressed;
  final VoidCallback onGalleryPressed;

  const _MissingIngredientsCard({
    required this.onCameraPressed,
    required this.onGalleryPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.orange.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xFFFFF3E0),
                child: Icon(
                  Icons.document_scanner_outlined,
                  color: Colors.orange,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'İçindekiler Bulunamadı',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      'Bu ürünün içindekiler bilgisi Open Food '
                      'Facts veritabanında bulunmuyor. Ürün '
                      'etiketini tarayarak içeriği OCR ile '
                      'okuyabilirsiniz.',
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onCameraPressed,
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: const Text('Kamerayla Tara'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onGalleryPressed,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Galeriden Seç'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PersonalAnalysisLoadingCard extends StatelessWidget {
  const _PersonalAnalysisLoadingCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: const Row(
        children: [
          SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Text(
              'Sağlık profilinize göre ürün '
              'analiz ediliyor...',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

class _PersonalAnalysisErrorCard extends StatelessWidget {
  final String message;

  const _PersonalAnalysisErrorCard({required this.message});

  @override
  Widget build(BuildContext context) {
    final String displayedMessage = message.replaceFirst('Exception: ', '');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.orange.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: Colors.orange),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Kişisel analiz yapılamadı: '
              '$displayedMessage',
              style: const TextStyle(fontSize: 14, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}
