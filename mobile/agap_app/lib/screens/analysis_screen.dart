import 'package:flutter/material.dart';
class AnalysisScreen extends StatelessWidget{
  const AnalysisScreen({super.key});
  @override
  Widget build (BuildContext context){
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
                    onTap:() {},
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
               Subtitle: const Text(
                'Telefondaki bir ürün fotoğrafından analiz et',
               )

            ),
          ),
          ],
          ),
        ),
        );
  }
}