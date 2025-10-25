import 'package:flutter/material.dart';
import 'package:positron_invoice_portal/main.dart';

class HoverSnackbar {
  static OverlayEntry? _overlayEntry;

  static void show(String message,
      {Duration duration = const Duration(seconds: 3)}) {
    if (_overlayEntry != null) return; // Prevent multiple snackbars

    final overlay = navigatorKey.currentState?.overlay;
    if (overlay == null) return;

    _overlayEntry = OverlayEntry(
      builder: (context) {
        final viewInsets = MediaQuery.of(context).viewInsets.bottom;
        final bottomPadding = viewInsets > 0 ? viewInsets + 20 : 50.0;

        return Positioned(
          left: 20,
          right: 20,
          bottom: bottomPadding,
          child: _HoverSnackbarWidget(message: message),
        );
      },
    );

    overlay.insert(_overlayEntry!);

    Future.delayed(duration, () {
      _overlayEntry?.remove();
      _overlayEntry = null;
    });
  }
}

class _HoverSnackbarWidget extends StatelessWidget {
  final String message;

  const _HoverSnackbarWidget({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 8,
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          message,
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}