import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/splash_screen.dart';
import 'screens/main_navigation.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://hnumhyalnbqamurbdcjj.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImhudW1oeWFsbmJxYW11cmJkY2pqIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzI2MzkwMzcsImV4cCI6MjA4ODIxNTAzN30.wxBc9WV27LSFrbgg9XzcHTVD_yzzJ6HboJ8kCaZ6Ek0',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Skill Internship Mapper",

      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Poppins',
      ),

      home: SplashScreen(), 
    );
  }
}