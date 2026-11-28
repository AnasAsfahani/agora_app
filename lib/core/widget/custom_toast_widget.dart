import 'dart:developer';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';
import 'package:flutter/material.dart';
import '../../main.dart';
import '../routes/app_navigator.dart';

class ElegantNotificationService {
  static OverlayEntry? _currentOverlayEntry;
  static void showSuccessToast(String title, String message) {
    _showNotification(
      ElegantNotification.success(
        animationCurve: Curves.bounceInOut,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(8),
          topRight: Radius.circular(8),
        ),
        toastDuration: const Duration(milliseconds: 2500),
        position: Alignment.topCenter,
        animation: AnimationType.fromTop,
        background: _getBackgroundColor(),
        title: Text(
          title,
          style: TextStyle(color: _getTextColor()),
        ),
        description: Text(
          message,
          style: TextStyle( color: _getTextColor()),
        ),
      ),
    );
  }

  static void showErrorToast(String title, String message) {
    _showNotification(
      ElegantNotification.error(
        animationCurve: Curves.bounceInOut,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(8),
          topRight: Radius.circular(8),
        ),
        toastDuration: const Duration(milliseconds: 2500),
        position: Alignment.topCenter,
        animation: AnimationType.fromTop,
        background: _getBackgroundColor(),
        title: Text(
          title,
          style: TextStyle( color: _getTextColor()),
        ),
        description: Text(
          message,
          style: TextStyle( color: _getTextColor()),
        ),
      ),
    );
  }

  static void showInfoToast(String title, String message) {
    _showNotification(
      ElegantNotification.info(
        height: 120,
        animationCurve: Curves.bounceInOut,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(8),
          topRight: Radius.circular(8),
        ),
        toastDuration: const Duration(milliseconds: 2500),
        position: Alignment.topCenter,
        animation: AnimationType.fromTop,
        background: _getBackgroundColor(),
        title: Text(
          title,
          style: TextStyle( color: _getTextColor()),
        ),
        description: Text(
          message,
          style: TextStyle( color: _getTextColor()),
        ),
      ),
    );
  }

  static void _showNotification(ElegantNotification notification) {
    _dismissCurrentNotification();

    final overlay = navigatorKey.currentState?.overlay;
    if (overlay == null) {
      log("❌check setup navigator key in material app");
      return;
    }

    _currentOverlayEntry = OverlayEntry(
      builder:
          (context) => Positioned(
        top: 50,
        left: 20,
        right: 20,
        child: Material(color: Colors.transparent, child: notification),
      ),
    );

    overlay.insert(_currentOverlayEntry!);

    Future.delayed(notification.toastDuration, () {
      _dismissCurrentNotification();
    });
  }

  static void _dismissCurrentNotification() {
    if (_currentOverlayEntry != null) {
      try {
        _currentOverlayEntry?.remove();
        _currentOverlayEntry = null;
      } catch (e) {
        log("⚠️ dismissNotification failed: $e");
      }
    }
  }

  static Color _getBackgroundColor() {
    final context = navigatorKey.currentContext;
    if (context == null) return Colors.grey[900]!;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? const Color(0xFF2C2C2C) : Colors.white;
  }

  static Color _getTextColor() {
    final context = navigatorKey.currentContext;
    if (context == null) return Colors.white;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? Colors.white : Colors.black;
  }
}
