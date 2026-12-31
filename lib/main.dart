import 'package:flutter/material.dart';

void main() {
  runApp(const ErasmusSplitApp());
}

class ErasmusSplitApp extends StatelessWidget {
  const ErasmusSplitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Erasmus Split',
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      home: Scaffold(appBar: AppBar(title: const Text('Erasmus Split'))),
    );
  }
}
