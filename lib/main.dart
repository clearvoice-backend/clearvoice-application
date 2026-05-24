import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'features/auth/presentation/auth_screen.dart';
import 'core/network/supabase_client.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ⚠️ Remplace par TES vraies valeurs Supabase
  await Supabase.initialize(
    url: "https://jxbdxkpfzwnfsneoccmj.supabase.co",
    anonKey: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imp4YmR4a3BmenduZnNuZW9jY21qIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzkzMDM4MDYsImV4cCI6MjA5NDg3OTgwNn0.n_FrOgVKM2LXoDh0wLvlyeU4HHZYi0Bmz_WJEtOwTCI",
  );

  runApp(const ClearVoiceApp());
}

class ClearVoiceApp extends StatelessWidget {
  const ClearVoiceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ClearVoice',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFFF8F0),
        fontFamily: 'Inter',
      ),
      home: const AuthScreen(),
    );
  }
}