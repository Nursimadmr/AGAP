import 'package:flutter/material.dart';
import 'analysis_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
@override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AGAP'),
      ),
      body:Padding(
        padding:const EdgeInsets.all(20),
        child: ListView(
          children:[
            const Icon(
              Icons.health_and_safety,
              size:80,
              color:Colors.green,),
              const SizedBox( height: 16,),
              const Text(
            'AGAP',
            textAlign: TextAlign.center,
            style:TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,  
              color:Colors.green,
            ),
          ),
          const SizedBox( height:8,),
           const Text(
              'Akıllı Gıda İçerik Analiz Platformu',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height:36,),
            Card(
              elevation:4,
              shape:RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child:ListTile(
                leading:const CircleAvatar(
                 backgroundColor: Color(0xFFE8F5E9),
                  child: Icon(
                    Icons.flash_on,
                    color: Colors.green,
                  ),
                ),
                title: const Text(
                  'Hızlı Analiz',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: const Text(
                  'Giriş yapmadan ürün etiketini hızlıca analiz edin.',
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios,
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AnalysisScreen(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(
              height: 16,
            ),
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE3F2FD),
                  child: Icon(
                    Icons.person_outline,
                    color: Colors.blue,
                  ),
                ),
                title: const Text(
                  'Kişisel Analiz',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: const Text(
                  'İntolerans ve beslenme profilinize özel değerlendirme alın.',
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios,
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(
              height: 24,
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orangeAccent.shade100,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Colors.orange,
                  ),
                  SizedBox(
                    width: 12,
                  ),
                  Expanded(
                    child: Text(
                      'AGAP bilgilendirme ve karar destek amacı taşır; '
                      'tıbbi teşhis koymaz.',
                      style: TextStyle(
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
} 
                