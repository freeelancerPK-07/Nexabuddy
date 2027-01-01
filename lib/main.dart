import 'package:flutter/material.dart';

import 'core/theme/buddy_theme.dart';
import 'features/onboarding/screens/launch_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NexaBuddyApp());
}

class NexaBuddyApp extends StatelessWidget {
  const NexaBuddyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nexa Buddy',
      debugShowCheckedModeBanner: false,
      theme: BuddyTheme.light,
      home: const LaunchScreen(),
    );
  }
}
