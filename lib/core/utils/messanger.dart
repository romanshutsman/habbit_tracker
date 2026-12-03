import 'package:flutter/material.dart';

void showSnackBar(BuildContext context, String message) {
  // Optional: Hides any currently visible SnackBar so they don't stack up
  ScaffoldMessenger.of(context).hideCurrentSnackBar();

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
  );
}
