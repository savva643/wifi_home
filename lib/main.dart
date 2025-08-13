import 'package:flutter/material.dart';
import 'screens/menu_screen.dart';

void main() => runApp(const RouterAdminApp());

class RouterAdminApp extends StatelessWidget {
  const RouterAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Router Admin',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const MenuScreen(), // Стартуем с экрана меню
    );
  }
}