import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../models/event.dart';
import '../../services/event_service.dart';
import '../../services/rsvp_service.dart';

class MyRsvpsScreen extends StatefulWidget {
  const MyRsvpsScreen({super.key});

  @override
  State<MyRsvpsScreen> createState() => _MyRsvpsScreenState();
}

class _MyRsvpsScreenState extends State<MyRsvpsScreen> {
  final _ids = RsvpService().myEventIds();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My RSVPs')),
      body: StreamBuilder<List<String>>(
        stream: _ids,
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final ids = snapshot.data!;
          if (ids.isEmpty) return const Center(child: Text('No RSVPs yet'));
          return ListView(
            children: [for (final id in ids) _RsvpTile(id, key: ValueKey(id))],
          );
        },
      ),
    );
  }
}

class _RsvpTile extends StatefulWidget {
  const _RsvpTile(this.id, {super.key});

  final String id;

  @override
  State<_RsvpTile> createState() => _RsvpTileState();
}

class _RsvpTileState extends State<_RsvpTile> {
  late final _event = EventService().watch(widget.id);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Event?>(
      stream: _event,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const ListTile(title: Text('Loading…'));
        }
        final e = snapshot.data;
        if (e == null) {
          return ListTile(
            title: const Text('Event removed'),
            trailing: TextButton(
              onPressed: () => RsvpService().cancel(widget.id),
              child: const Text('Clear'),
            ),
          );
        }
        return ListTile(
          leading: const Icon(Icons.event_available),
          title: Text(e.title),
          subtitle: Text(DateFormat('d MMM yyyy, h:mm a').format(e.startAt)),
          onTap: () => context.pushNamed('eventDetail', pathParameters: {'id': e.id}),
        );
      },
    );
  }
}
