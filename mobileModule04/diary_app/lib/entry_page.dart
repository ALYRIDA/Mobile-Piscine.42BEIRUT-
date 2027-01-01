import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'feelings.dart';

class EntryPage extends StatelessWidget {
  const EntryPage({super.key, required this.entry});

  final QueryDocumentSnapshot entry;

  Future<void> delete(BuildContext context) async {
    try {
      await entry.reference.delete();
      if (!context.mounted) return;
      Navigator.pop(context);
    } on FirebaseException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete: ${e.code}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green.shade50,
      appBar: AppBar(
        title: Text(entry['title']),
        actions: [
          IconButton(
            onPressed: () => delete(context),
            icon: const Icon(Icons.delete, color: Colors.red),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Icon(feelings[entry['icon']], size: 60, color: Colors.green),
          const SizedBox(height: 10),
          Text(
            entry['date'].toDate().toString().substring(0, 16),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Text(entry['text'], style: const TextStyle(fontSize: 18)),
        ],
      ),
    );
  }
}
