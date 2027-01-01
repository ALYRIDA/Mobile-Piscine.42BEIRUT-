import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'feelings.dart';
import 'entry_page.dart';

class EntryList extends StatelessWidget {
  const EntryList({super.key});

  @override
  Widget build(BuildContext context) {
    final email = FirebaseAuth.instance.currentUser?.email;
    return StreamBuilder(
      stream: FirebaseFirestore.instance
          .collection('notes')
          .where('usermail', isEqualTo: email)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Could not load your entries.'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final entries = snapshot.data!.docs.toList();
        entries.sort((a, b) => b['date'].compareTo(a['date']));
        if (entries.isEmpty) {
          return const Center(child: Text('No entries yet.'));
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
          children: [
            for (final entry in entries)
              Card(
                child: ListTile(
                  leading: Icon(feelings[entry['icon']], color: Colors.green),
                  title: Text(entry['title']),
                  subtitle: Text(
                    entry['date'].toDate().toString().substring(0, 16),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EntryPage(entry: entry),
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}
