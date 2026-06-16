import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'data/services/memory_service.dart';
import 'features/chat/chat_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final memory = MemoryService();
  await memory.init();
  runApp(const ProviderScope(child: GustavoApp()));
}

class GustavoApp extends StatelessWidget {
  const GustavoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gustavo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0D0D1A),
        colorScheme: const ColorScheme.dark(primary: Color(0xFF534AB7)),
      ),
      home: const ChatScreen(),
    );
  }
}
