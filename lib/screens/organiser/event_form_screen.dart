import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../models/event.dart';
import '../../services/event_service.dart';

class EventFormScreen extends StatefulWidget {
  const EventFormScreen({super.key, this.id});

  final String? id;

  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = EventService();
  final _title = TextEditingController();
  final _venue = TextEditingController();
  final _capacity = TextEditingController();
  final _description = TextEditingController();
  String _category = eventCategories.first;
  DateTime _startAt = DateTime.now().add(const Duration(days: 1));
  Blob? _poster;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (widget.id != null) _load();
  }

  Future<void> _load() async {
    _busy = true;
    try {
      final e = await _service.fetch(widget.id!);
      if (!mounted) return;
      _title.text = e.title;
      _venue.text = e.venue;
      _capacity.text = '${e.capacity}';
      _description.text = e.description;
      _category = e.category;
      _startAt = e.startAt;
      _poster = e.poster;
      setState(() => _busy = false);
    } catch (e) {
      // Stay disabled so blank fields cannot overwrite the event.
      _show('Could not load event: $e');
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _venue.dispose();
    _capacity.dispose();
    _description.dispose();
    super.dispose();
  }

  void _show(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickPoster() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 60,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (bytes.length > 700000) return _show('Image too large, pick another');
    if (mounted) setState(() => _poster = Blob(bytes));
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _startAt.isBefore(now) ? now : _startAt,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_startAt),
    );
    if (time == null || !mounted) return;
    setState(() => _startAt =
        DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await _service.save(widget.id, {
        'title': _title.text.trim(),
        'venue': _venue.text.trim(),
        'capacity': int.parse(_capacity.text),
        'description': _description.text.trim(),
        'category': _category,
        'startAt': Timestamp.fromDate(_startAt),
        'poster': _poster,
        if (widget.id == null) 'createdBy': FirebaseAuth.instance.currentUser!.uid,
      });
      if (mounted) context.pop();
    } catch (e) {
      _show('Save failed: $e');
      if (mounted) setState(() => _busy = false);
    }
  }

  String? _required(String? v) => v == null || v.trim().isEmpty ? 'Required' : null;

  Widget _field(TextEditingController controller, String label,
      {int lines = 1, TextInputType? type, String? Function(String?)? check}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        maxLines: lines,
        keyboardType: type,
        decoration: InputDecoration(labelText: label),
        validator: check ?? _required,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.id == null ? 'New event' : 'Edit event')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _field(_title, 'Title'),
              _field(_venue, 'Venue'),
              _field(_capacity, 'Capacity', type: TextInputType.number, check: (v) {
                final n = int.tryParse(v ?? '');
                return n != null && n > 0 ? null : 'Enter a number above 0';
              }),
              _field(_description, 'Description', lines: 4),
              DropdownButtonFormField<String>(
                key: ValueKey(_category),
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: [
                  for (final c in eventCategories) DropdownMenuItem(value: c, child: Text(c)),
                ],
                onChanged: (v) => _category = v!,
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_month),
                label: Text(DateFormat('d MMM yyyy, h:mm a').format(_startAt)),
              ),
              OutlinedButton.icon(
                onPressed: _pickPoster,
                icon: const Icon(Icons.image),
                label: Text(_poster == null ? 'Add poster' : 'Change poster'),
              ),
              if (_poster != null) Image.memory(_poster!.bytes, height: 180),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _busy ? null : _save,
                child: Text(_busy ? 'Please wait…' : 'Save event'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
