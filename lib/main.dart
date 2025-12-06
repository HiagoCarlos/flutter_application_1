import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'job_provider.dart';
import 'screens.dart'; 
void main() {
  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => JobProvider())],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: LoginScreen(),
      ),
    ),
  );
}