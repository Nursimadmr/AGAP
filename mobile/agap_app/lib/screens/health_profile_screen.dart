import 'package:flutter/material.dart';
import 'personal_analysis_screen.dart';
import '../database/database_helper.dart';
import '../models/health_profile.dart';

class HealthProfileScreen extends StatefulWidget {
  const HealthProfileScreen({super.key});

  @override
  State<HealthProfileScreen> createState() {
    return _HealthProfileScreenState();
  }
}

class _HealthProfileScreenState extends State<HealthProfileScreen> {
  bool _hasGlutenIntolerance = false;
  bool _hasCeliacDisease = false;
  bool _hasLactoseIntolerance = false;
  bool _hasEggAllergy = false;
  bool _hasSoyAllergy = false;
  bool _hasPeanutAllergy = false;
  bool _hasNutAllergy = false;
  bool _isVegan = false;
  bool _isVegetarian = false;

  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadHealthProfile();
  }

  Future<void> _loadHealthProfile() async {
    try {
      final HealthProfile? profile = await DatabaseHelper.instance
          .getHealthProfile();

      if (!mounted) {
        return;
      }

      if (profile != null) {
        setState(() {
          _hasGlutenIntolerance = profile.hasGlutenIntolerance;
          _hasCeliacDisease = profile.hasCeliacDisease;
          _hasLactoseIntolerance = profile.hasLactoseIntolerance;
          _hasEggAllergy = profile.hasEggAllergy;
          _hasSoyAllergy = profile.hasSoyAllergy;
          _hasPeanutAllergy = profile.hasPeanutAllergy;
          _hasNutAllergy = profile.hasNutAllergy;
          _isVegan = profile.isVegan;
          _isVegetarian = profile.isVegetarian;
        });
      }
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Sağlık profili yüklenemedi:$error'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _saveHealthProfile() async {
    setState(() {
      _isSaving = true;
    });

    final HealthProfile profile = HealthProfile(
      hasGlutenIntolerance: _hasGlutenIntolerance,
      hasCeliacDisease: _hasCeliacDisease,
      hasLactoseIntolerance: _hasLactoseIntolerance,
      hasEggAllergy: _hasEggAllergy,
      hasSoyAllergy: _hasSoyAllergy,
      hasPeanutAllergy: _hasPeanutAllergy,
      hasNutAllergy: _hasNutAllergy,
      isVegan: _isVegan,
      isVegetarian: _isVegetarian,
    );
    try {
      await DatabaseHelper.instance.saveHealthProfile(profile);
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sağlık profiliniz başarıyla kaydedildi.'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) {
            return PersonalAnalysisScreen();
          },
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Sağlık profili kaydedilemedi:$error'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (!mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sağlık Profili')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: ListView(
                children: [
                  const Icon(
                    Icons.health_and_safety,
                    size: 80,
                    color: Colors.green,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Profilinizi Kişiselleştirin',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Size özel içerik analizi yapabilmemiz için '
                    'intolerans, alerji ve beslenme tercihlerinizi seçin.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'İntolerans ve sağlık durumu',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  CheckboxListTile(
                    value: _hasGlutenIntolerance,
                    title: const Text('Gluten intoleransı'),
                    subtitle: const Text(
                      'Gluten içeren veya risk taşıyan içerikleri belirtir.',
                    ),
                    onChanged: (value) {
                      setState(() {
                        _hasGlutenIntolerance = value ?? false;
                      });
                    },
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                  CheckboxListTile(
                    value: _hasCeliacDisease,
                    title: const Text('Çölyak'),
                    subtitle: const Text(
                      'Gluten değerlendirmesinde daha hassas uyarılar gösterir.',
                    ),
                    onChanged: (value) {
                      setState(() {
                        _hasCeliacDisease = value ?? false;
                      });
                    },
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                  CheckboxListTile(
                    value: _hasLactoseIntolerance,
                    title: const Text('Laktoz intoleransı'),
                    subtitle: const Text(
                      'Süt ve süt türevleri için kişisel uyarılar oluşturur.',
                    ),
                    onChanged: (value) {
                      setState(() {
                        _hasLactoseIntolerance = value ?? false;
                      });
                    },
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Alerjiler',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  CheckboxListTile(
                    value: _hasEggAllergy,
                    title: const Text('Yumurta alerjisi'),
                    onChanged: (value) {
                      setState(() {
                        _hasEggAllergy = value ?? false;
                      });
                    },
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                  CheckboxListTile(
                    value: _hasSoyAllergy,
                    title: const Text('Soya alerjisi'),
                    onChanged: (value) {
                      setState(() {
                        _hasSoyAllergy = value ?? false;
                      });
                    },
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                  CheckboxListTile(
                    value: _hasPeanutAllergy,
                    title: const Text('Yer fıstığı alerjisi'),
                    onChanged: (value) {
                      setState(() {
                        _hasPeanutAllergy = value ?? false;
                      });
                    },
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                  CheckboxListTile(
                    value: _hasNutAllergy,
                    title: const Text('Kuruyemiş alerjisi'),
                    onChanged: (value) {
                      setState(() {
                        _hasNutAllergy = value ?? false;
                      });
                    },
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Beslenme tercihleri',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SwitchListTile(
                    value: _isVegan,
                    title: const Text('Vegan'),
                    subtitle: const Text(
                      'Hayvansal kaynaklı içerikler için uyarı gösterir.',
                    ),
                    onChanged: (value) {
                      setState(() {
                        _isVegan = value;

                        if (_isVegan) {
                          _isVegetarian = false;
                        }
                      });
                    },
                  ),
                  SwitchListTile(
                    value: _isVegetarian,
                    title: const Text('Vejetaryen'),
                    subtitle: const Text(
                      'Et ve et türevi içerikler için uyarı gösterir.',
                    ),
                    onChanged: (value) {
                      setState(() {
                        _isVegetarian = value;

                        if (_isVegetarian) {
                          _isVegan = false;
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _saveHealthProfile,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text(
                              'Profili Kaydet ve Devam Et ',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
