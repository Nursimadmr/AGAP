import 'package:flutter/material.dart';
import 'analysis_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
@override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'AGAP',
        ),
      ),
      body: Center(
        child: Column(
        mainAxisAlignment: 
        MainAxisAlignment.center,
        children: [
          const Text(
            'AGAP',
            style:TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,  
              color:Colors.green,
            ),
          ),
          const SizedBox(
            height:20,
          ),
          const Text(
            'Akıllı Gıda İçerik Analiz Platformu',
          ),
          const SizedBox(
            height: 30,
          ),
          ElevatedButton(
            onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const AnalysisScreen(),
                ),
            );
          }, 
          child: const Text(
            'Analize Başla',
          ),
          ),
        ],  
        ),
      ),
    );
  }
}