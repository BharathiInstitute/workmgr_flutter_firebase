
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/state/app_state.dart';
import 'core/state/auth_gate.dart';
import 'features/dashboard/home_page.dart';

class WorkMgrApp extends StatelessWidget {
  const WorkMgrApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Work Manager — Flutter + Firebase',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      home: AuthGate(
        builder: (user) => ChangeNotifierProvider(
          create: (_) => AppState(db: FirebaseFirestore.instance, storage: FirebaseStorage.instance, auth: FirebaseAuth.instance)..start(),
          child: const HomePage(),
        ),
      ),
    );
  }
}
