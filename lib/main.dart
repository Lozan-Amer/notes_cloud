// Notes in the cloud: every note is saved in Cloud Firestore (Firebase).
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';

Future<void> main() async {
  // 1. Flutter must be ready before we talk to Firebase.
  WidgetsFlutterBinding.ensureInitialized();
  // 2. Connect the app to OUR Firebase project.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const NotesCloudApp());
}

class NotesCloudApp extends StatelessWidget {
  const NotesCloudApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: NotesScreen(),
      ),
    );
  }
}

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  // The "notes" collection in Firestore. It is created with the first note.
  final _notes = FirebaseFirestore.instance.collection('notes');
  final _input = TextEditingController();
  String _message = '';

  // Sends one new note to Firestore.
  Future<void> _addNote() async {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    try {
      await _notes.add({
        'text': text,
        'createdAt': FieldValue.serverTimestamp(),
      });
      _input.clear();
      setState(() => _message = '');
    } on FirebaseException catch (e) {
      // The security rules said no (or something else went wrong).
      setState(() => _message = 'Firestore: ${e.code}');
    }
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('פתקים בענן')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    decoration: const InputDecoration(
                      labelText: 'פתק חדש',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _addNote(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(onPressed: _addNote, child: const Text('שמור')),
              ],
            ),
          ),
          if (_message.isNotEmpty)
            Text(_message, style: const TextStyle(color: Colors.red)),
          Expanded(
            // StreamBuilder listens to Firestore: every change redraws the list.
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _notes.orderBy('createdAt', descending: true).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Firestore: ${snapshot.error}'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snapshot.data!.docs;
                if (docs.isEmpty) {
                  return const Center(child: Text('אין עדיין פתקים'));
                }
                return ListView(
                  children: [
                    for (final doc in docs)
                      ListTile(
                        leading: const Icon(Icons.sticky_note_2_outlined),
                        title: Text('${doc.data()['text']}'),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}