import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Ekranları içe aktarıyoruz
import 'screens/login_screen.dart';
import 'screens/home_screen.dart'; // Yeni Ana Ekranımız

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Firebase başlatma işlemi
    await Firebase.initializeApp();
  } catch (e) {
    // Demo modunda veya yapılandırma hatasında konsola bilgi ver
    debugPrint("Firebase başlatılamadı veya yapılandırma eksik: $e");
  }

  runApp(const BisikletApp());
}

class BisikletApp extends StatelessWidget {
  const BisikletApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bisiklet Kiralama',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Uygulamanın ana rengini tasarıma uygun Mavi yapıyoruz
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFFF5F5F5), // Hafif gri arka plan
        useMaterial3: true,

        // Text alanları için genel stil
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.grey[100],
        ),

        // AppBar teması
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      // Uygulama AuthGate ile başlar (Giriş kontrolü)
      home: const AuthGate(),
    );
  }
}

/// Kullanıcının giriş yapıp yapmadığını kontrol eden geçiş kapısı
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Eğer bağlantı bekleniyorsa yükleniyor göster
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Oturum açılmışsa -> Yeni Ana Ekrana (HomeScreen) git
        if (snapshot.hasData) {
          return const HomeScreen();
        }

        // Oturum kapalıysa -> Giriş Ekranına (LoginScreen) git
        return const LoginScreen();
      },
    );
  }
}