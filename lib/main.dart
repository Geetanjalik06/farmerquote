import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'AIzaSyCDEyom9oVkDsOYw5H2Kr6NOawKjrdQ1TY',
      appId: '1:617000028419:android:ff93a778a1b89e1b2b0136',
      messagingSenderId: '617000028419',
      projectId: 'farmerquote',
      storageBucket: 'farmerquote.firebasestorage.app',
    ),
  );

  runApp(
    const ProviderScope(
      child: FarmerQuoteApp(),
    ),
  );
}
