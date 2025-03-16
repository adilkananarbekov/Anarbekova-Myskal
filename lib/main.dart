import 'package:flutter/material.dart';
import 'login_screen.dart'; // Подключаем экран логина

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Login and Calculator',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: LoginScreen(), // Начальный экран — логин
    );
  }
}
