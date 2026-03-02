// lib/utils/exit_confirmation.dart
import 'package:flutter/material.dart';

Future<bool> showExitConfirmation(BuildContext context) async {
  return await showDialog<bool>(
        context: context,
        barrierDismissible: false, // User must tap a button
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 28),
              SizedBox(width: 12),
              Text('Exit App?', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          content: const Text(
            'Do you really want to close Seaweed Classifier AI?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false), // Stay in app
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade600,
              ),
              onPressed: () => Navigator.of(context).pop(true), // Exit
              child: const Text('Exit', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ) ??
      false; // If user taps outside → treat as Cancel
}
