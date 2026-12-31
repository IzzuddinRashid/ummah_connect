import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/event.dart';
import '../../providers/app_auth.dart';
import '../../services/event_service.dart';
import '../../widgets/rsvp_button.dart';

class EventDetailScreen extends StatefulWidget {
  const EventDetailScreen({super.key, required this.id});

  final String id;

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  final _service = EventService();
  late final _event = _service.watch(widget.id);

  Future<void> _delete() async {
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Delete this event?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(dialog, true), child: const Text('Delete')),
        ],
      ),
    );
    if (yes != true) return;
    try {
      await _service.delete(widget.id);
      router.pop();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Delete failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOrganizer = context.watch<AppAuth>().isOrganizer;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Event details'),
        actions: [
          if (isOrganizer) ...[
            IconButton(
              tooltip: 'Edit',
              icon: const Icon(Icons.edit),
              onPressed: () => context.pushNamed('editEvent', pathParameters: {'id': widget.id}),
            ),
            IconButton(tooltip: 'Delete', icon: const Icon(Icons.delete), onPressed: _delete),
          ],
        ],
      ),
      body: StreamBuilder<Event?>(
        stream: _event,
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final e = snapshot.data;
          if (e == null) return const Center(child: Text('Event not found'));
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (e.poster != null) Image.memory(e.poster!.bytes, height: 220, fit: BoxFit.cover),
              const SizedBox(height: 16),
              Text(e.title, style: Theme.of(context).textTheme.headlineSmall),
              ListTile(
                leading: const Icon(Icons.schedule),
                title: Text(DateFormat('EEE, d MMM yyyy, h:mm a').format(e.startAt)),
              ),
              ListTile(leading: const Icon(Icons.place), title: Text(e.venue)),
              ListTile(
                leading: const Icon(Icons.people),
                title: Text('${e.rsvpCount} of ${e.capacity} places taken'),
              ),
              Text(e.description),
              const SizedBox(height: 24),
              RsvpButton(event: e),
            ],
          );
        },
      ),
    );
  }
}
