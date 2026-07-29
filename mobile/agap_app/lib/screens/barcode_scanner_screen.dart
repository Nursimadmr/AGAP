import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class BarcodeScannerScreen extends StatefulWidget {
  const BarcodeScannerScreen({super.key});

  @override
  State<BarcodeScannerScreen> createState() {
    return _BarcodeScannerScreenState();
  }
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen> {
  final MobileScannerController _scannerController = MobileScannerController(
    facing: CameraFacing.back,
    detectionSpeed: DetectionSpeed.noDuplicates,
    detectionTimeoutMs: 250,
    autoStart: true,
  );

  bool _isBarcodeDetected = false;
  String? _detectedBarcode;

  Future<void> _handleBarcodeDetection(BarcodeCapture capture) async {
    if (_isBarcodeDetected || !mounted) {
      return;
    }
    String? barcodeValue;
    for (final Barcode barcode in capture.barcodes) {
      final String? rawValue = barcode.rawValue;

      if (rawValue != null && rawValue.trim().isNotEmpty) {
        barcodeValue = rawValue.trim();
        break;
      }
    }
    if (barcodeValue == null) {
      return;
    }
    debugPrint('Barkod algılandı:$barcodeValue');

    setState(() {
      _isBarcodeDetected = true;
      _detectedBarcode = barcodeValue;
    });
    await _scannerController.stop();
  }

  Future<void> _scanAgain() async {
    setState(() {
      _isBarcodeDetected = false;
      _detectedBarcode = null;
    });
    await _scannerController.start();
  }

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Barkod Tara'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _scannerController,
            onDetect: _handleBarcodeDetection,
            errorBuilder: (context, error) {
              debugPrint('Kamera hatası: $error');

              return Center(
                child: Container(
                  margin: const EdgeInsets.all(24),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    'Kamera başlatılamadı.\n$error',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              );
            },
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                decoration: ShapeDecoration(
                  shape: _ScannerOverlayShape(
                    borderColor: Colors.green,
                    borderRadius: 18,
                    borderLength: 35,
                    borderWidth: 4,
                    cutOutWidth: 290,
                    cutOutHeight: 170,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            top: 30,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                'Ürünün barkodunu yeşil alanın içine yerleştirin.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ),
          if (_isBarcodeDetected)
            Positioned(
              left: 20,
              right: 20,
              bottom: 35,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle,
                      size: 48,
                      color: Colors.green,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Barkod Okundu',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SelectableText(
                      _detectedBarcode ?? '',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _scanAgain,
                            child: const Text('Tekrar Tara'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context, _detectedBarcode);
                            },
                            child: const Text('Barkodu Kullan'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ScannerOverlayShape extends ShapeBorder {
  final Color borderColor;
  final double borderRadius;
  final double borderLength;
  final double borderWidth;
  final double cutOutWidth;
  final double cutOutHeight;

  const _ScannerOverlayShape({
    required this.borderColor,
    required this.borderRadius,
    required this.borderLength,
    required this.borderWidth,
    required this.cutOutWidth,
    required this.cutOutHeight,
  });

  @override
  EdgeInsetsGeometry get dimensions {
    return EdgeInsets.zero;
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    return Path();
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    return Path()..addRect(rect);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final double left = rect.center.dx - cutOutWidth / 2;

    final double top = rect.center.dy - cutOutHeight / 2;

    final Rect cutOutRect = Rect.fromLTWH(left, top, cutOutWidth, cutOutHeight);

    final RRect roundedCutOut = RRect.fromRectAndRadius(
      cutOutRect,
      Radius.circular(borderRadius),
    );

    final Path backgroundPath = Path()
      ..addRect(rect)
      ..addRRect(roundedCutOut)
      ..fillType = PathFillType.evenOdd;

    final Paint backgroundPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.55);

    canvas.drawPath(backgroundPath, backgroundPaint);

    final Paint borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth;

    final Path borderPath = Path();

    borderPath.moveTo(left, top + borderLength);
    borderPath.lineTo(left, top + borderRadius);
    borderPath.quadraticBezierTo(left, top, left + borderRadius, top);
    borderPath.lineTo(left + borderLength, top);

    borderPath.moveTo(left + cutOutWidth - borderLength, top);
    borderPath.lineTo(left + cutOutWidth - borderRadius, top);
    borderPath.quadraticBezierTo(
      left + cutOutWidth,
      top,
      left + cutOutWidth,
      top + borderRadius,
    );
    borderPath.lineTo(left + cutOutWidth, top + borderLength);

    borderPath.moveTo(left, top + cutOutHeight - borderLength);
    borderPath.lineTo(left, top + cutOutHeight - borderRadius);
    borderPath.quadraticBezierTo(
      left,
      top + cutOutHeight,
      left + borderRadius,
      top + cutOutHeight,
    );
    borderPath.lineTo(left + borderLength, top + cutOutHeight);

    borderPath.moveTo(left + cutOutWidth - borderLength, top + cutOutHeight);
    borderPath.lineTo(left + cutOutWidth - borderRadius, top + cutOutHeight);
    borderPath.quadraticBezierTo(
      left + cutOutWidth,
      top + cutOutHeight,
      left + cutOutWidth,
      top + cutOutHeight - borderRadius,
    );
    borderPath.lineTo(left + cutOutWidth, top + cutOutHeight - borderLength);

    canvas.drawPath(borderPath, borderPaint);
  }

  @override
  ShapeBorder scale(double t) {
    return this;
  }
}
