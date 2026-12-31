import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/event.dart';
import '../../providers/app_auth.dart';
import '../../services/event_service.dart';

class EventListScreen extends StatefulWidget {
  const EventListScreen({super.key});

  @override
  State<EventListScreen> createState() => _EventListScreenState();
}

class _EventListScreenState extends State<EventListScreen> {
  final _events = EventService().watchAll();
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final isOrganizer = context.watch<AppAuth>().isOrganizer;
    return Scaffold(
      appBar: AppBar(
        title: const Text('UmmahConnect'),
        actions: [
          IconButton(
            tooltip: 'Announcements',
            icon: const Icon(Icons.campaign),
            onPressed: () => context.pushNamed('announcements'),
          ),
          IconButton(
            tooltip: 'My RSVPs',
            icon: const Icon(Icons.event_available),
            onPressed: () => context.pushNamed('myRsvps'),
          ),
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.person),
            onPressed: () => context.pushNamed('profile'),
          ),
        ],
      ),
      floatingActionButton: isOrganizer
          ? FloatingActionButton(
              onPressed: () => context.pushNamed('newEvent'),
              child: const Icon(Icons.add),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Search title or category',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Event>>(
              stream: _events,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final events = snapshot.data!
                    .where((e) => '${e.title} ${e.category}'.toLowerCase().contains(_query))
                    .toList();
                if (events.isEmpty) {
                  return const Center(child: Text('No events found'));
                }
                return GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 420,
                    mainAxisExtent: 250,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: events.length,
                  itemBuilder: (context, i) => _EventCard(events[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard(this.event);

  final Event event;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.pushNamed('eventDetail', pathParameters: {'id': event.id}),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: event.poster == null
                  ? const Icon(Icons.event, size: 64)
                  : Image.memory(event.poster!.bytes, fit: BoxFit.cover),
            ),
            ListTile(
              title: Text(event.title, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(
                '${event.category} • ${DateFormat('d MMM, h:mm a').format(event.startAt)}',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
