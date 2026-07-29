import 'package:flutter/material.dart';

import '../models/analysis_result.dart';

class PersonalAnalysisResultCard extends StatelessWidget {
  final AnalysisResult result;

  const PersonalAnalysisResultCard({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    Color cardColor;
    Color borderColor;
    IconData icon;
    String title;

    switch (result.riskLevel) {
      case RiskLevel.safe:
        cardColor = Colors.green.shade50;
        borderColor = Colors.green;
        icon = Icons.verified_rounded;
        title = 'Ürün Güvenli';
        break;

      case RiskLevel.caution:
        cardColor = Colors.orange.shade50;
        borderColor = Colors.orange;
        icon = Icons.warning_amber_rounded;
        title = 'Dikkat Edilmeli';
        break;

      case RiskLevel.high:
        cardColor = Colors.red.shade50;
        borderColor = Colors.red;
        icon = Icons.dangerous_rounded;
        title = 'Yüksek Risk';
        break;

      case RiskLevel.unknown:
        cardColor = const Color(0xFFFFF8E1);
        borderColor = Colors.orange;
        icon = Icons.help_outline_rounded;
        title = 'Analiz Yapılamadı';
        break;
    }

    final bool analysisAvailable = result.riskLevel != RiskLevel.unknown;

    final bool hasWarnings = result.warnings.isNotEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: borderColor, size: 30),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: borderColor,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (analysisAvailable) ...[
                      const SizedBox(height: 4),
                      Text(
                        'AGAP Güven Puanı: '
                        '${result.safetyScore}/100',
                        style: TextStyle(
                          color: borderColor,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Risk Sayısı: ${result.riskCount}',
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (analysisAvailable) ...[
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: result.safetyScore / 100,
                minHeight: 9,
                backgroundColor: Colors.white,
                color: borderColor,
              ),
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '${result.safetyScore}%',
                style: TextStyle(
                  color: borderColor,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          if (hasWarnings)
            ...result.warnings.map((warning) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '• ',
                      style: TextStyle(
                        color: borderColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        warning,
                        style: const TextStyle(fontSize: 14, height: 1.5),
                      ),
                    ),
                  ],
                ),
              );
            })
          else if (analysisAvailable)
            const Text(
              'Ürün içeriğinde sağlık profilinizle eşleşen '
              'belirgin bir risk bulunamadı.',
              style: TextStyle(fontSize: 14, height: 1.5),
            )
          else
            const Text(
              'Ürün hakkında yeterli içerik bilgisi bulunmadığı '
              'için güvenli veya riskli olduğuna karar verilemedi.',
              style: TextStyle(fontSize: 14, height: 1.5),
            ),
        ],
      ),
    );
  }
}
