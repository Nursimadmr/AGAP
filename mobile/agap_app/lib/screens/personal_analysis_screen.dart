import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'analysis_screen.dart';
import 'health_profile_screen.dart';
import 'home_screen.dart';
import 'barcode_scanner_screen.dart';
import '../services/open_food_facts_service.dart';
import '../models/product.dart';
import 'product_result_screen.dart';

class PersonalAnalysisScreen extends StatelessWidget {
  final OpenFoodFactsService _openFoodFactsService = OpenFoodFactsService();
  PersonalAnalysisScreen({super.key});

  void _openAnalysisScreen(BuildContext context, ImageSource source) {
    debugPrint('PERSONAL ekranından açılıyor: $source');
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
    return Scaffold(
      appBar: AppBar(title: const Text('Kişisel Analiz')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            const CircleAvatar(
              radius: 55,
              backgroundColor: Colors.green,
              child: Icon(Icons.person, size: 60, color: Colors.white),
            ),
            const SizedBox(height: 20),
            const Text(
              'Hoş Geldiniz',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'Kişisel analiz paneliniz hazır.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 35),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.green.shade100),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Yeni Kişisel Analiz',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Ürün etiketini ekleyerek sağlık profilinize özel analiz başlatın.',
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _AnalysisOptionButton(
                          icon: Icons.camera_alt_rounded,
                          title: 'Kamera',
                          color: Colors.green,
                          onTap: () {
                            _openAnalysisScreen(context, ImageSource.camera);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _AnalysisOptionButton(
                          icon: Icons.photo_library_rounded,
                          title: 'Galeri',
                          color: Colors.blue,
                          onTap: () {
                            _openAnalysisScreen(context, ImageSource.gallery);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _AnalysisOptionButton(
                          icon: Icons.qr_code_scanner_rounded,
                          title: 'Barkod',
                          color: Colors.orange,
                          onTap: () async {
                            final String? barcode =
                                await Navigator.push<String>(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) {
                                      return const BarcodeScannerScreen();
                                    },
                                  ),
                                );

                            if (barcode == null || !context.mounted) {
                              return;
                            }

                            try {
                              final Product product =
                                  await _openFoodFactsService
                                      .getProductByBarcode(barcode);

                              debugPrint('Ürün adı: ${product.productName}');
                              debugPrint('Marka: ${product.brand}');
                              debugPrint(
                                'İçindekiler: ${product.ingredientsText}',
                              );

                              if (!context.mounted) {
                                return;
                              }

                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) {
                                    return ProductResultScreen(
                                      product: product,
                                    );
                                  },
                                ),
                              );
                            } catch (e) {
                              debugPrint('API hatası: $e');

                              if (!context.mounted) {
                                return;
                              }
                             final String errorMessage=e.toString().replaceFirst('Exception: ','');
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                 '$errorMessage\n'
                                 'Ürün etiketini kamera veya galeriden tarayabilirsiniz',
                                  ),
                                  backgroundColor: Colors.orange,
                                  duration:const Duration(seconds: 4),
                                  behavior:SnackBarBehavior.floating, 
                                ),
                              );
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),
            // Profil Bilgilerim kartı
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE8F5E9),
                  child: Icon(Icons.person_outline, color: Colors.green),
                ),
                title: const Text(
                  'Profil Bilgilerim',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                subtitle: const Text(
                  'Sağlık bilgilerini görüntüle ve düzenle.',
                ),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const HealthProfileScreen(),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 14),

            // Son Analizler kartı
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE3F2FD),
                  child: Icon(Icons.history, color: Colors.blue),
                ),
                title: const Text(
                  'Son Analizler',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                subtitle: const Text('Geçmiş analizlerinizi görüntüleyin.'),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Analiz geçmişi ekranı daha sonra eklenecek.',
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 14),

            // Favoriler kartı
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFFFEBEE),
                  child: Icon(Icons.favorite_border, color: Colors.red),
                ),
                title: const Text(
                  'Favoriler',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                subtitle: const Text('Kaydettiğiniz ürünleri görüntüleyin.'),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Favoriler ekranı daha sonra eklenecek.'),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 14),

            // Çıkış Yap kartı
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFFFF3E0),
                  child: Icon(Icons.logout, color: Colors.orange),
                ),
                title: const Text(
                  'Çıkış Yap',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                subtitle: const Text(
                  'Hesabınızdan güvenli şekilde çıkış yapın.',
                ),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const HomeScreen()),
                    (route) => false,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnalysisOptionButton extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  const _AnalysisOptionButton({
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 30, color: color),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
