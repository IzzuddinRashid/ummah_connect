import 'package:flutter/material.dart';

import '../models/event.dart';
import '../services/rsvp_service.dart';

class RsvpButton extends StatefulWidget {
  const RsvpButton({super.key, required this.event});

  final Event event;

  @override
  State<RsvpButton> createState() => _RsvpButtonState();
}

class _RsvpButtonState extends State<RsvpButton> {
  final _service = RsvpService();
  late final _going = _service.isGoing(widget.event.id);
  bool _busy = false;

  Future<void> _toggle(bool going) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    String message;
    try {
      message = going
          ? await _service.cancel(widget.event.id)
          : await _service.join(widget.event.id);
    } catch (e) {
      message = 'RSVP failed: $e';
    }
    messenger.showSnackBar(SnackBar(content: Text(message)));
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: _going,
      builder: (context, snapshot) {
        final going = snapshot.data ?? false;
        final full = widget.event.rsvpCount >= widget.event.capacity;
        final past = widget.event.startAt.isBefore(DateTime.now());
        final blocked = _busy || !snapshot.hasData || past || (full && !going);
        return FilledButton(
          onPressed: blocked ? null : () => _toggle(going),
          child: Text(past
              ? 'Event has started'
              : going
                  ? 'Cancel RSVP'
                  : full
                      ? 'Event full'
                      : 'RSVP'),
        );
      },
    );
  }
}
