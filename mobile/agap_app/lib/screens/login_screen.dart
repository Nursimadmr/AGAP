import 'package:flutter/material.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget{
  const LoginScreen({super.key}); // Bu LoginScreen nesnesini oluşturmayı sağlar
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}
class _LoginScreenState extends State<LoginScreen>{
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  
  final TextEditingController _emailController = 
      TextEditingController();
    
    final TextEditingController _passwordController =
      TextEditingController();
      
      bool _isPasswordVisible = false;
    
    @override
     void dispose(){
      _emailController.dispose();
      _passwordController.dispose();
      super.dispose();
     }
    
    @override
    Widget build(BuildContext context) {
   return Scaffold(
      appBar: AppBar(
      title: const Text ('Giriş Yap'),
      ),
      body:SingleChildScrollView(
        child: Padding(
          padding:const EdgeInsets.all(24), 
          child: Form(
            key:_formKey,
            child:Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.account_circle,
                  size:90,
                  color: Colors.green,
                  ),
                  const SizedBox(
                    height:20,
                    ),
                    const Text(
                      'AGAP a Giriş',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize:28,
                        fontWeight: FontWeight.bold,
                      ),
                      ),
                      const SizedBox(height: 10,),
                  const Text(
                    'Kişisel analiz sonuçları için hesabınıza giriş yapın.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color:Colors.grey,
                    ),
                    ),
                      const SizedBox(height: 32,),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'E-Posta',
                          hintText: 'eposta@ornek.com',
                          prefixIcon:Icon(
                            Icons.email_outlined,
                            ),
                            border:OutlineInputBorder(),
                        ),
                        validator: (value){
                          if (value==null || value.trim().isEmpty){
                            return 'Lütfen e-posta adresinizi girin.';
                          }
                          if(!value.contains('@')||
                          !value.contains('.')){
                            return 'Geçerli bir e-posta adresi girin.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20,),
                     TextFormField(
                      controller: _passwordController,
                      obscureText: !_isPasswordVisible,
                      decoration: InputDecoration(
                      labelText: 'Şifre',
                      prefixIcon: const Icon(
                      Icons.lock_outline,
                    ),
                           suffixIcon: IconButton(
                            onPressed: () {
                              setState(() {
                                _isPasswordVisible=!_isPasswordVisible;
                              });                               
                          },
                          icon:Icon(
                            _isPasswordVisible? Icons.visibility_off:Icons.visibility,
                            ),
                          ),
                          border: const OutlineInputBorder(),
                          ),
                          validator: (value){
                            if(value==null|| value.isEmpty){
                              return 'Lütfen şifrenizi girin';
                            }
                            if(value.length < 6){
                              return 'Şifre en az 6 kararkter olmalıdır.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 28,),

                        ElevatedButton(
                          onPressed:(){
                            final bool isValid=_formKey.currentState?.validate() ??
                                  false;
                          if (!isValid){
                            return;
                          }
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text(
                            'Giriş bilgileri doğrulandı.',
                            ),
                            ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                        ),
                      ),
                      child: const Text(
                        'Giriş Yap',
                        style: TextStyle(
                          fontSize:17,
                          fontWeight: FontWeight.bold,
                        ),
                        ),
                        ),
                        const SizedBox(
                          height:12,
                        ),
                        const SizedBox(height: 8,),
                        TextButton(
                        onPressed: () {
                        Navigator.push(
                         context,
                       MaterialPageRoute(
                       builder: (context) => const RegisterScreen(),
                        ),
                         );
                        },
                        child: const Text(
                          'Hesabın yok mu? Hesap oluştur',
                          ),
                          ),
                        TextButton(
                          onPressed:() {
                            Navigator.pop(context);
                          },
                          child: const Text(
                            'Hızlı analize devam et',
                            ),
                        ),
              ],
            ),
            ),
        ),
        ),
    );
  }
}