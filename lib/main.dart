import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

// Your custom files
import 'firebase_options.dart';
import 'auth/auth_provider.dart';
import 'auth/login_screen.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'screens/home_screen.dart';

void main() async {
  // Ensure Flutter is ready before talking to native Android/iOS code
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase using the configuration you generated
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    // Inject the authentication state globally
    ChangeNotifierProvider(
      create: (_) => ChatAuthProvider(),
      child: const ChatApp(),
    ),
  );
}

class ChatApp extends StatelessWidget {
  const ChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chat App',
      theme: ThemeData(
        primarySwatch: Colors.teal,
      ),
      // Here is the magic router:
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // If the stream is still loading, show a spinner
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }

          // If Firebase says we have a valid user, go straight to Home!
          if (snapshot.hasData) {
            return const HomeScreen();
          }

          // Otherwise, show the Login screen
          return const LoginScreen();
        },
      ),
    );
  }
}