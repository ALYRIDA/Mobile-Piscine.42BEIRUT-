import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'feelings.dart';

class NewEntryPage extends StatefulWidget {
  const NewEntryPage({super.key});

  @override
  State<NewEntryPage> createState() => _NewEntryPageState();
}

class _NewEntryPageState extends State<NewEntryPage> {
  final title = TextEditingController();
  final text = TextEditingController();
  String feeling = 'satisfied';

  @override
  void dispose() {
    title.dispose();
    text.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> save() async {
    if (title.text.trim().isEmpty || text.text.trim().isEmpty) {
      showMessage('Please write a title and a text.');
      return;
    }
    try {
      await FirebaseFirestore.instance.collection('notes').add({
        'usermail': FirebaseAuth.instance.currentUser?.email,
        'date': Timestamp.now(),
        'title': title.text.trim(),
        'icon': feeling,
        'text': text.text.trim(),
      });
      if (!mounted) return;
      Navigator.pop(context);
    } on FirebaseException catch (e) {
      if (!mounted) return;
      showMessage('Could not save: ${e.code}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green.shade50,
      appBar: AppBar(title: const Text('New entry')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: title,
            decoration: const InputDecoration(labelText: 'Title'),
          ),
          const SizedBox(height: 20),
          const Text('How do you feel today?'),
          Wrap(
            children: [
              for (final f in feelings.entries)
                IconButton(
                  iconSize: 36,
                  color: f.key == feeling ? Colors.green : Colors.grey,
                  onPressed: () => setState(() => feeling = f.key),
                  icon: Icon(f.value),
                ),
            ],
          ),
          const SizedBox(height: 20),
          TextField(
            controller: text,
            maxLines: 6,
            decoration: const InputDecoration(labelText: 'Your text'),
          ),
          const SizedBox(height: 20),
          FilledButton(onPressed: save, child: const Text('Save')),
        ],
      ),
    );
  }
}
