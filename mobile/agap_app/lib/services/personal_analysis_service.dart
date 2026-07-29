import '../models/health_profile.dart';
import '../models/product.dart';
import 'package:agap_app/models/analysis_result.dart';

class PersonalAnalysisService {
  AnalysisResult analyze({
    required Product product,
    required HealthProfile profile,
  }) {
    final List<String> warnings = [];
    final String ingredients = product.ingredientsText.trim().toLowerCase();
    final bool ingredientsUnivailable =
        ingredients.isEmpty ||
        ingredients == 'bilgi bulunamadı' ||
        ingredients == 'bilgi bulunamadı' ||
        ingredients == 'içindekiler bilgisi bulunamadı' ||
        ingredients == 'içindekiler bilgisi bulunamadı';

    if (ingredientsUnivailable) {
      return const AnalysisResult(
        warnings: [
          'Ürünün içindekiler bilgisi bulunamadığı için kişisel analiz yapılamadı',
        ],
        riskLevel: RiskLevel.unknown,
        riskCount: 0,
        safetyScore: 0,
      );
    }

    final List<String> glutenKeywords = [
      'buğday',
      'arpa',
      'çavdar',
      'malt',
      'gluten',
      'wheat',
      'barley',
      'rye',
    ];
    if (profile.hasGlutenIntolerance || profile.hasCeliacDisease) {
      final List<String> detectedGlutenIngredients = glutenKeywords.where((
        keyword,
      ) {
        return ingredients.contains(keyword);
      }).toList();

      if (detectedGlutenIngredients.isNotEmpty) {
        warnings.add(
          'Bu ürün gluten açısından risk taşıyor'
          'Tespit edilen içerikler: ${detectedGlutenIngredients.join(', ')}',
        );
      }
    }
    final List<String> lactoseKeywords = [
      'süt',
      'milk',
      'lactose',
      'laktoz',
      'peynir',
      'cheese',
      'tereyağı',
      'butter',
      'krema',
      'cream',
      'yoğurt',
      'whey',
      'casein',
    ];
    if (profile.hasLactoseIntolerance) {
      final List<String> detectedLactoseIngredients = lactoseKeywords.where((
        keyword,
      ) {
        return ingredients.contains(keyword);
      }).toList();

      if (detectedLactoseIngredients.isNotEmpty) {
        warnings.add(
          'Bu ürün laktoz intoleransı açısından risk taşıyor'
          'Tespit edilen içerikler: ${detectedLactoseIngredients.join(', ')}',
        );
      }
    }
    final List<String> eggKeywords = [
      'yumurta',
      'egg',
      'albumin',
      'ovalbumin',
      'yumurta akı',
      'yumurta sarısı',
    ];

    if (profile.hasEggAllergy) {
      final List<String> detectedEggIngredients = eggKeywords.where((keyword) {
        return ingredients.contains(keyword);
      }).toList();

      if (detectedEggIngredients.isNotEmpty) {
        warnings.add(
          'Bu ürün yumurta alerjisi açısından risk taşıyor. '
          'Tespit edilen içerikler: '
          '${detectedEggIngredients.join(', ')}.',
        );
      }
    }
    final List<String> soyKeywords = [
      'soya',
      'soy',
      'soybean',
      'soya unu',
      'soya proteini',
      'soya lesitini',
      'soy lecithin',
    ];

    if (profile.hasSoyAllergy) {
      final List<String> detectedSoyIngredients = soyKeywords.where((keyword) {
        return ingredients.contains(keyword);
      }).toList();

      if (detectedSoyIngredients.isNotEmpty) {
        warnings.add(
          'Bu ürün soya alerjisi açısından risk taşıyor. '
          'Tespit edilen içerikler: '
          '${detectedSoyIngredients.join(', ')}.',
        );
      }
    }
    final List<String> peanutKeywords = ['yer fıstığı', 'peanut', 'groundnut'];

    if (profile.hasPeanutAllergy) {
      final List<String> detectedPeanutIngredients = peanutKeywords.where((
        keyword,
      ) {
        return ingredients.contains(keyword);
      }).toList();

      if (detectedPeanutIngredients.isNotEmpty) {
        warnings.add(
          'Bu ürün yer fıstığı alerjisi açısından risk taşıyor. '
          'Tespit edilen içerikler: '
          '${detectedPeanutIngredients.join(', ')}.',
        );
      }
    }
    final List<String> nutKeywords = [
      'fındık',
      'hazelnut',
      'badem',
      'almond',
      'ceviz',
      'walnut',
      'antep fıstığı',
      'pistachio',
      'kaju',
      'cashew',
    ];

    if (profile.hasNutAllergy) {
      final List<String> detectedNutIngredients = nutKeywords.where((keyword) {
        return ingredients.contains(keyword);
      }).toList();

      if (detectedNutIngredients.isNotEmpty) {
        warnings.add(
          'Bu ürün kuruyemiş alerjisi açısından risk taşıyor. '
          'Tespit edilen içerikler: '
          '${detectedNutIngredients.join(', ')}.',
        );
      }
    }
    final List<String> animalBasedKeywords = [
      'süt',
      'milk',
      'peynir',
      'cheese',
      'tereyağı',
      'butter',
      'krema',
      'cream',
      'yoğurt',
      'yoghurt',
      'whey',
      'peynir altı suyu',
      'kazein',
      'casein',
      'yumurta',
      'egg',
      'albumin',
      'ovalbumin',
      'bal',
      'honey',
      'jelatin',
      'gelatin',
      'et',
      'meat',
      'tavuk',
      'chicken',
      'balık',
      'fish',
      'karides',
      'shrimp',
      'domuz',
      'pork',
      'sığır',
      'beef',
    ];

    if (profile.isVegan) {
      final List<String> detectedAnimalBasedIngredients = animalBasedKeywords
          .where((keyword) {
            return ingredients.contains(keyword);
          })
          .toList();

      if (detectedAnimalBasedIngredients.isNotEmpty) {
        warnings.add(
          'Bu ürün vegan beslenmeye uygun olmayabilir. '
          'Tespit edilen hayvansal içerikler: '
          '${detectedAnimalBasedIngredients.join(', ')}.',
        );
      }
    }
    final List<String> meatAndFishKeywords = [
      'et',
      'meat',
      'tavuk',
      'chicken',
      'hindi',
      'turkey',
      'balık',
      'fish',
      'ton balığı',
      'tuna',
      'somon',
      'salmon',
      'karides',
      'shrimp',
      'domuz',
      'pork',
      'sığır',
      'beef',
      'dana',
      'kuzu',
      'lamb',
      'jelatin',
      'gelatin',
    ];

    if (profile.isVegetarian) {
      final List<String> detectedMeatAndFishIngredients = meatAndFishKeywords
          .where((keyword) {
            return ingredients.contains(keyword);
          })
          .toList();

      if (detectedMeatAndFishIngredients.isNotEmpty) {
        warnings.add(
          'Bu ürün vejetaryen beslenmeye uygun olmayabilir. '
          'Tespit edilen içerikler: '
          '${detectedMeatAndFishIngredients.join(', ')}.',
        );
      }
    }
    final int riskCount = warnings.length;

    RiskLevel riskLevel;
    int safetyScore;

    if (riskCount == 0) {
      riskLevel = RiskLevel.safe;
      safetyScore = 100;
    } else if (riskCount == 1) {
      riskLevel = RiskLevel.caution;
      safetyScore = 70;
    } else if (riskCount == 2) {
      riskLevel = RiskLevel.high;
      safetyScore = 40;
    } else {
      riskLevel = RiskLevel.high;
      safetyScore = 20;
    }

    return AnalysisResult(
      warnings: warnings,
      riskLevel: riskLevel,
      riskCount: riskCount,
      safetyScore: safetyScore,
    );
  }
}
