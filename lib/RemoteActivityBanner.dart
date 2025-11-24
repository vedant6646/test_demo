import 'package:flutter/material.dart';

class RemoteActivityBanner extends StatelessWidget {
  const RemoteActivityBanner({required this.onSimulate, super.key});

  final VoidCallback onSimulate;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            const Expanded(
              child: Text(
                'Need to confirm real-time sync? Simulate a collaborator editing the list.',
              ),
            ),
            FilledButton.tonalIcon(
              onPressed: onSimulate,
              icon: const Icon(Icons.cloud_sync),
              label: const Text('Sync Now'),
            ),
          ],
        ),
      ),
    );
  }
}