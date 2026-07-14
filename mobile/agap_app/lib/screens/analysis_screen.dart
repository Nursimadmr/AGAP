import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({super.key});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  final ImagePicker _picker = ImagePicker();
  XFile? _selectedImage;
  bool _isAnalyzing = false;
  Future<void>_pickImage(ImageSource source) async{
   try{
    final XFile? image = await _picker.pickImage(
      source: source,
     imageQuality: 85, 
     );
     if(image == null){
      return;
     }
     if(!mounted){
      return;
     }
     setState(() {
       _selectedImage = image;
     });
     ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Fotoğraf başarıyla seçildi.'),
      ),
     );
   }catch (error){
    if(!mounted){
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(
        'Fotoğraf seçilirken bir hata oluştu:$error',
        ),
        ),
    );
   }
  }
  Future <void> _analyzeImage() async{
    if(_selectedImage == null){
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen önce bir fotoğraf seçin',
        ),
        ),
        );
        return;
    }
  
  setState( () {
    _isAnalyzing = true;
  });
  try {
    await Future.delayed(
      const Duration(seconds: 2,),
    );
    if(!mounted){
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(
        'Analiz işlemi için sistem hazır',
      ),
      ),
      );
 } catch (error) {
  if (!mounted) {
    return;
  }

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        'Analiz sırasında bir hata oluştu: $error',
      ),
    ),
  );
 } finally { if (mounted) {
     setState(() {
    _isAnalyzing = false;
  });
}
 }
 }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:AppBar(
      title:const Text('Analiz'),
      ),
      body:Padding(
      padding: const EdgeInsets.all(16),
      child: ListView(
        children: [
          const Center(
            child:Text(
             '🔬 Ürün Analizi',
             style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
             ), 
            ),
          ),
          const SizedBox(
            height:10,
          ),
          const Center(
            child:Text(
              'Ürünü analiz etmek için aşağıdaki yöntemlerden birini seç',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize:16,
                color:Colors.green,
              ),
            ),
          ),
          const SizedBox(
            height:30,
          ),
          Card(
            child:ListTile(
              leading:const Icon(
               Icons.camera_alt, 
              ),
              title:const Text(
                'Fotoğraf Çek',
                ),
                subtitle: const Text(
                  'Kamerayı kullanarak ürün etiketini analiz et',
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios,
                    ),
                    onTap:() {
                      _pickImage(ImageSource.camera);
                    },
              ),
          ),
          const SizedBox(
            height:12,
          ),
          Card(
            child: ListTile(
              leading: const Icon(
                Icons.photo_library,
                color:Colors.blue,
              ),
              title: const Text(
                'Galeriden Seç',
                ),
               subtitle: const Text(
                'Telefondaki bir ürün fotoğrafını analiz et',
               ),
               trailing: const Icon (
                Icons.arrow_forward_ios,
               ),
               onTap:(){
                _pickImage(ImageSource.gallery);
               },
               ),
          ),
          const SizedBox(
            height:12,
          ),
          Card(
            child:ListTile(
              leading:const Icon(
                Icons.qr_code_scanner,
                color: Colors.orange,
                ),
                title: const Text(
                  'Barkod Tara',
                  ),
                  subtitle: const Text(
                    'Ürünün barkodunu kamerayla okut',
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios,
                    ),
                    onTap: () {},
                    ),
          ),
          if(_selectedImage!=null)...[
            const SizedBox(
              height:24,
          ),
          const Text(
            'Seçilen Görsel',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(
            height:12,
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.file(
                File(_selectedImage!.path),
                height:240,
                width:double.infinity,
                fit:BoxFit.cover,
              ),
            ),
            const SizedBox(
              height:10 ,
              ),
          Text(
            _selectedImage!.name,
            textAlign: TextAlign.center,
            style:const TextStyle( 
              color: Colors.grey,
              ),
            ),
           const SizedBox(
            height:20,
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isAnalyzing ? null: _analyzeImage,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric( vertical:16,),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  ),
                  child: _isAnalyzing ? const SizedBox(
                    height:24,
                    width:24,
                    child:CircularProgressIndicator(
                      strokeWidth:3,
                    ),
                    )
                    : const Text(
                      'İçeriği Analiz Et',
                      style:TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      ),
              ), 
              ),
          ],
          ],
          ),
        ),
        );
  }
}