class IngredientAnalysisService {
  List<String> analyze(String text) {
    final lowerText = text.toLowerCase();
    List<String> warnings = [];

    if (lowerText.contains("buğday")) {
      warnings.add("❌Bu ürün gluten içeriyor");
    }
    if (lowerText.contains("arpa")) {
      warnings.add("❌Arpa bulundu");
    }
    if (lowerText.contains("çavdar")) {
      warnings.add("❌Çavdar bulundu");
    }
    if (lowerText.contains("yulaf")) {
      warnings.add("⚠️ Yulaf içeriyor");
    }
    return warnings;
  }
}
