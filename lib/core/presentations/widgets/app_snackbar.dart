import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ovo_ui/Constant/Color.dart';

/// Shows a floating snackbar via Flutter's ScaffoldMessenger.
///
/// Use this instead of `Get.snackbar`: on GetX 4.6.6 it can throw
/// "No Overlay widget found" (message never shows) and an open GetX snackbar
/// makes the next `Get.back()` close the snackbar instead of the route.
void showAppSnackbar(String message, {bool isError = true}) {
  final context = Get.key.currentContext;
  if (context == null) return;

  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? Colors.red : darkpurple,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        content: Text(message, style: const TextStyle(color: Colors.white)),
      ),
    );
}
