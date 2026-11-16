import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';

/// Unified loading screen widget following DRY principle
/// This is the ONLY loading screen you should use across the app
///
/// Usage examples:
/// ```dart
/// // OCR Scanning
/// AppLoadingScreen(
///   badge: "OCR SCANNING",
///   messages: ["Membaca gambar...", "Mengekstrak teks..."],
/// )
///
/// // CV Generation
/// AppLoadingScreen(
///   badge: "AI PROCESSING",
///   messages: ["Menganalisa Profil...", "Menyusun Struktur..."],
/// )
///
/// // Simple loading
/// AppLoadingScreen(
///   messages: ["Loading..."],
/// )
/// ```
class AppLoadingScreen extends StatelessWidget {
  final String? badge;

  final List<String> messages;

  final Duration messageDuration;

  final TextStyle? messageStyle;

  final TextStyle? badgeStyle;
  final IconData? badgeIcon;

  const AppLoadingScreen({
    super.key,
    this.badge,
    required this.messages,
    this.messageDuration = const Duration(milliseconds: 1800),
    this.messageStyle,
    this.badgeStyle,
    this.badgeIcon,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (badge != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      badgeIcon ?? Icons.autorenew,
                      size: 16,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      badge!,
                      style:
                          badgeStyle ??
                          Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                            color: colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
            ],

            SizedBox(
              height: 40,
              child: TypewriterText(
                strings: messages,
                style:
                    messageStyle ??
                    Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w300,
                      color: colorScheme.onSurface,
                    ),
                pauseBetween: messageDuration,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
