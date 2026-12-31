import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/app_auth.dart';
import '../../services/announcement_service.dart';

class AnnouncementsScreen extends StatefulWidget {
  const AnnouncementsScreen({super.key});

  @override
  State<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen> {
  final _service = AnnouncementService();
  late final _stream = _service.watch();

  @override
  Widget build(BuildContext context) {
    final isOrganizer = context.watch<AppAuth>().isOrganizer;
    return Scaffold(
      appBar: AppBar(title: const Text('Announcements')),
      floatingActionButton: isOrganizer
          ? FloatingActionButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => const _PostDialog(),
              ),
              child: const Icon(Icons.add),
            )
          : null,
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) return const Center(child: Text('No announcements yet'));
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, i) => Card(
              margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: ListTile(
                title: Text(docs[i].data()['title'] as String? ?? ''),
                subtitle: Text(docs[i].data()['body'] as String? ?? ''),
                trailing: isOrganizer
                    ? IconButton(
                        tooltip: 'Delete',
                        icon: const Icon(Icons.delete),
                        onPressed: () => _service.delete(docs[i].id),
                      )
                    : null,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PostDialog extends StatefulWidget {
  const _PostDialog();

  @override
  State<_PostDialog> createState() => _PostDialogState();
}

class _PostDialogState extends State<_PostDialog> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _body = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  String? _required(String? v) => v == null || v.trim().isEmpty ? 'Required' : null;

  Future<void> _post() async {
    if (!_formKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final write = AnnouncementService().post(_title.text.trim(), _body.text.trim());
    navigator.pop();
    try {
      await write;
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Post failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New announcement'),
      scrollable: true,
      content: Form(
        key: _formKey,
        child: Column(
          children: [
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Title'),
              validator: _required,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _body,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Message'),
              validator: _required,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: _post, child: const Text('Post')),
      ],
    );
  }
}
