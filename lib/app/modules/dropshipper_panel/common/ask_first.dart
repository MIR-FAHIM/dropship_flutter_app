import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// A yes/no question. False also when it is closed without an answer.
Future<bool> askFirst(
  String title, {
  required String text,
  required String yes,
}) async =>
    await Get.dialog<bool>(
      // Not Get.back: that closes an open message instead of the question.
      Builder(
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(text),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('না'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(yes),
            ),
          ],
        ),
      ),
    ) ??
    false;
