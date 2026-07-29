enum RiskLevel { safe, caution, high, unknown }

class AnalysisResult {
  final List<String> warnings;
  final RiskLevel riskLevel;
  final int riskCount;
  final int safetyScore;

  const AnalysisResult({
    required this.warnings,
    required this.riskLevel,
    required this.riskCount,
    required this.safetyScore,
  });
}
