import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_auth.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AppAuth>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('UmmahConnect'),
        actions: [
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: auth.logout,
          ),
        ],
      ),
      body: Center(
        child: Text(
          'Assalamualaikum, ${auth.name}\nRole: ${auth.role}',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    );
  }
}
