class HealthProfile {
  final int id;
  final bool hasGlutenIntolerance;
  final bool hasCeliacDisease;
  final bool hasLactoseIntolerance;
  final bool hasEggAllergy;
  final bool hasSoyAllergy;
  final bool hasPeanutAllergy;
  final bool hasNutAllergy;
  final bool isVegan;
  final bool isVegetarian;

  const HealthProfile({
    this.id = 1,
    required this.hasGlutenIntolerance,
    required this.hasCeliacDisease,
    required this.hasLactoseIntolerance,
    required this.hasEggAllergy,
    required this.hasSoyAllergy,
    required this.hasPeanutAllergy,
    required this.hasNutAllergy,
    required this.isVegan,
    required this.isVegetarian,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'has_gluten_intolerance': hasGlutenIntolerance ? 1 : 0,
      'has_celiac_disease': hasCeliacDisease ? 1 : 0,
      'has_lactose_intolerance': hasLactoseIntolerance ? 1 : 0,
      'has_egg_allergy': hasEggAllergy ? 1 : 0,
      'has_soy_allergy': hasSoyAllergy ? 1 : 0,
      'has_peanut_allergy': hasPeanutAllergy ? 1 : 0,
      'has_nut_allergy': hasNutAllergy ? 1 : 0,
      'is_vegan': isVegan ? 1 : 0,
      'is_vegetarian': isVegetarian ? 1 : 0,
    };
  }

  factory HealthProfile.fromMap(Map<String, dynamic> map) {
    return HealthProfile(
      id: map['id'] as int,
      hasGlutenIntolerance: map['has_gluten_intolerance'] == 1,
      hasCeliacDisease: map['has_celiac_disease'] == 1,
      hasLactoseIntolerance: map['has_lactose_intolerance'] == 1,
      hasEggAllergy: map['has_egg_allergy'] == 1,
      hasSoyAllergy: map['has_soy_allergy'] == 1,
      hasPeanutAllergy: map['has_peanut_allergy'] == 1,
      hasNutAllergy: map['has_nut_allergy'] == 1,
      isVegan: map['is_vegan'] == 1,
      isVegetarian: map['is_vegetarian'] == 1,
    );
  }
}
