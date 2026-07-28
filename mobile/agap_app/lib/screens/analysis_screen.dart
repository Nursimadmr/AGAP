import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/product.dart';
import '../services/open_food_facts_service.dart';
import 'product_result_screen.dart';
import '../widgets/analysis_header_card.dart';
import '../widgets/analysis_method_button.dart';
import '../widgets/selected_image_card.dart';
import '../services/text_recognition_service.dart';
import '../services/ingredient_analysis_service.dart';
import 'barcode_scanner_screen.dart';

class AnalysisScreen extends StatefulWidget {
  final ImageSource? initialSource;
  const AnalysisScreen({super.key, this.initialSource});

  @override
  State<AnalysisScreen> createState() {
    return _AnalysisScreenState();
  }
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  final ImagePicker _picker = ImagePicker();
  final TextRecognitionService _textRecognitionService =
      TextRecognitionService(); //OCR Servisi
  final IngredientAnalysisService _ingredientAnalysisService =
      IngredientAnalysisService(); //İçerik Analiz Servisi
  final OpenFoodFactsService _openFoodFactsService = OpenFoodFactsService();

  XFile? _selectedImage;
  bool _isAnalyzing = false;
  bool _isFetchingProduct = false;

  String _recognizedText =
      ''; // Bu değişken fotoğraftan OCR ile okunan yazıyı tutar
  List<String> _analysisWarnings = []; //şimdilik boş

  @override
  void initState() {
    super.initState();
    if (widget.initialSource != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _pickImage(widget.initialSource!);
      });
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        imageQuality: 85,
      );
      //Kullanıcı fotoğraf seçmeden pencereyi kapatırsa işlem yapılmaz
      if (image == null) {
        return;
      }
      //Ekran kapanmışsa setState çalıştırılmaz
      if (!mounted) {
        return;
      }

      setState(() {
        _selectedImage = image;
        _recognizedText =
            ''; // Yeni fotoğraf seçilince önceki OCR sonucunu temizler
        _analysisWarnings = [];
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fotoğraf başarıyla seçildi.')),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Fotoğraf seçilirken bir hata oluştu: $error')),
      );
    }
  }

  void _removeSelectedImage() {
    setState(() {
      _selectedImage = null; // seçili fotoğrafı ekrandan kaldırır
      _recognizedText = ''; // Fotoğraf kaldırılınca OCR sonucunu da temizler
      _analysisWarnings = [];
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Seçilen fotoğraf kaldırıldı.')),
    );
  }

  Future<void> _analyzeImage() async {
    if (_selectedImage == null) {
      // Kullanıcı fotoğraf seçmeden analiz butonuna basarsa uyarı verir
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen önce bir fotoğraf seçin.')),
      );

      return;
    }

    setState(() {
      _isAnalyzing = true; //Analiz başladığında yükleme animasyonunu açar
      _recognizedText = ''; // Önceki OCR sonucunu temizler
    });

    try {
      final String result = await _textRecognitionService.recognizeText(
        _selectedImage!.path,
      ); // Seçilen görselin dosya yolunu OCR servisine gönderir

      if (!mounted) {
        return;
      }
      setState(() {
        _recognizedText = result; //OCR sonucunu ekran değişkenine kaydeder
      });

      final warnings = _ingredientAnalysisService.analyze(result);
      setState(() {
        _recognizedText = result;
        _analysisWarnings = warnings;
      });

      if (result.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Fotoğrafta okunabilir bir yazı bulunamadı'),
          ),
        );
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fotoğraftaki yazılar başarıyla okundu.')),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('OCR işlemi sırasında hata oluştu: $error')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isAnalyzing =
              false; //OCR işlemi başarılı veya hatalı sonuçlansada yükleme animasyonunu kapatır
        });
      }
    }
  }

  Future<void> _scanBarcodeAndFetchProduct() async {
    final String? barcode = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) {
          return const BarcodeScannerScreen();
        },
      ),
    );

    if (barcode == null || barcode.trim().isEmpty) {
      return;
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _isFetchingProduct = true;
    });

    try {
      final Product product = await _openFoodFactsService.getProductByBarcode(
        barcode,
      );

      if (!mounted) {
        return;
      }

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) {
            return ProductResultScreen(product: product);
          },
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      final String errorMessage = error.toString().replaceFirst(
        'Exception: ',
        '',
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isFetchingProduct = false;
        });
      }
    }
  }

  @override
  void dispose() {
    //Kulllanıcı ekrandan çıktığında OCR servisini kapatır
    _textRecognitionService.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F7),
      appBar: AppBar(
        centerTitle: true,
        elevation: 0,
        backgroundColor: const Color(0xFFF7F9F7),
        foregroundColor: Colors.black87,
        title: const Text(
          'Ürün Analizi',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            AnalysisHeaderCard(),
            const SizedBox(height: 30),
            const Text(
              'Analiz Yöntemi',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'Ürün etiketini nasıl eklemek istediğini seç.',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                AnalysisMethodButton(
                  icon: Icons.camera_alt_rounded,
                  title: 'Fotoğraf',
                  subtitle: 'Kamerayla çek',
                  color: Colors.green,
                  onTap: () {
                    _pickImage(ImageSource.camera);
                  },
                ),
                const SizedBox(width: 10),
                AnalysisMethodButton(
                  icon: Icons.photo_library_rounded,
                  title: 'Galeri',
                  subtitle: 'Cihazdan seç',
                  color: Colors.blue,
                  onTap: () {
                    _pickImage(ImageSource.gallery);
                  },
                ),
                const SizedBox(width: 10),
                AnalysisMethodButton(
                  icon: _isFetchingProduct
                      ? Icons.hourglass_top_rounded
                      : Icons.qr_code_scanner_rounded,
                  title: _isFetchingProduct ? 'Aranıyor' : 'Barkod',
                  subtitle: _isFetchingProduct
                      ? 'Ürün getiriliyor'
                      : 'Ürünü hızlı tara',
                  color: Colors.orange,
                  onTap: () {
                    if (_isFetchingProduct) {
                      return;
                    }

                    _scanBarcodeAndFetchProduct();
                  },
                ),
              ],
            ),
            if (_selectedImage != null) ...[
              const SizedBox(height: 28),
              SelectedImageCard(
                imagePath: _selectedImage!.path,
                imageName: _selectedImage!.name,
                onChange: () {
                  _pickImage(ImageSource.gallery);
                },
                onRemove: _removeSelectedImage,
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed:
                      _isAnalyzing //OCR çalışırken butona tekrar basılmasını engeller
                      ? null
                      : _analyzeImage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.green.shade300,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child:
                      _isAnalyzing //Analiz devam ediyorsa yükleme simgesi gösterir
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 3,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 12),
                            Text(
                              'Etiket okunuyor...',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.document_scanner_rounded),
                            SizedBox(width: 8),
                            Text(
                              'Etiketi Oku',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              // OCR sonucu boş değilse sonuç kartını gösterir.
              if (_recognizedText.isNotEmpty) ...[
                const SizedBox(height: 18),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.green.shade100),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            height: 42,
                            width: 42,
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.document_scanner_outlined,
                              color: Colors.green.shade700,
                            ),
                          ),

                          const SizedBox(width: 10),

                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Okunan Etiket Metni',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Fotoğraftan algılanan yazılar',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Icon(
                            Icons.check_circle_rounded,
                            color: Colors.green.shade600,
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      Divider(color: Colors.grey.shade200),

                      const SizedBox(height: 10),

                      SelectableText(
                        _recognizedText,
                        style: TextStyle(
                          height: 1.6,
                          fontSize: 14,
                          color: Colors.grey.shade800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              if (_analysisWarnings.isNotEmpty) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.orange.shade100),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.health_and_safety_rounded,
                            color: Colors.orange.shade700,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            "İçerik Analizi",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ..._analysisWarnings.map(
                        (warning) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.arrow_right, size: 20),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  warning,
                                  style: const TextStyle(fontSize: 15),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
