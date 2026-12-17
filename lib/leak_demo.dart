// DEMO ONLY: what happens to a "secret" that is written inside the app.
import 'package:flutter/material.dart';

// WRONG ON PURPOSE: a secret key inside the code.
const aiKey = 'sk-demo-SECRET-12345';

void main() {
  runApp(
    const MaterialApp(
      home: Scaffold(
        body: Center(child: Text('Calling the AI with the key: $aiKey')),
      ),
    ),
  );
}