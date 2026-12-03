import 'package:flutter/material.dart';

/// Displays an access-denied modal when a Teacher attempts to open an
/// admin-only route such as Fee Defaulters Report.
Future<void> showAccessDeniedDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final colorScheme = Theme.of(dialogContext).colorScheme;
      return AlertDialog(
        icon: Icon(
          Icons.lock_outline_rounded,
          color: colorScheme.error,
          size: 36,
        ),
        title: const Text('Access Denied: Admin Privileges Required'),
        content: const Text(
          'Your active role is Teacher. Switch to School Admin in the top bar '
          'to view the Fee Defaulters Report.',
        ),
        actions: <Widget>[
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('OK'),
          ),
        ],
      );
    },
  );
}

