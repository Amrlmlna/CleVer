import 'dart:ui';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/utils/custom_snackbar.dart';
import '../../auth/utils/auth_guard.dart';
import '../../cv/providers/cv_generation_provider.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:clever/l10n/generated/app_localizations.dart';

typedef OnEntityParsed = void Function(Map<String, dynamic> data);

class VoiceInputPill extends ConsumerStatefulWidget {
  final String entityType;
  final OnEntityParsed onParsed;
  final bool isCompact;
  final SpeechToText? speech;
  final bool Function(BuildContext)? authCheck;

  const VoiceInputPill({
    super.key,
    required this.entityType,
    required this.onParsed,
    this.isCompact = false,
    this.speech,
    this.authCheck,
  });

  @override
  ConsumerState<VoiceInputPill> createState() => _VoiceInputPillState();
}

class _VoiceInputPillState extends ConsumerState<VoiceInputPill>
    with SingleTickerProviderStateMixin {
  late final SpeechToText _speechToText = widget.speech ?? SpeechToText();
  bool _isListening = false;
  bool _isProcessing = false;
  bool _speechAvailable = false;
  String _lastWords = '';

  late AnimationController _animationController;
  late Animation<double> _expansionAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _expansionAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutQuart,
    );
    _initSpeech();
  }

  @override
  void dispose() {
    final wasListening = _isListening;
    _isListening = false;
    if (wasListening) {
      _speechToText.stop();
    }
    _animationController.dispose();
    super.dispose();
  }

  void _initSpeech() async {
    try {
      final available = await _speechToText.initialize(
        onError: (error) {
          if (mounted) {
            setState(() {
              _isListening = false;
            });
            _animationController.reverse();
          }
        },
        onStatus: (status) {
          if (status == 'notListening' &&
              _isListening &&
              !_isProcessing &&
              mounted) {
            _stopListeningAndProcess();
          }
        },
      );
      if (mounted) {
        setState(() => _speechAvailable = available);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _speechAvailable = false);
      }
    }
  }

  bool _isAuthorized() {
    if (widget.authCheck != null) return widget.authCheck!(context);
    if (Firebase.apps.isEmpty) return true;
    return AuthGuard.check(context);
  }

  void _startListening() async {
    if (!_isAuthorized()) return;
    setState(() {
      _lastWords = '';
    });

    if (!_speechAvailable) {
      if (mounted) {
        CustomSnackBar.showWarning(
          context,
          AppLocalizations.of(context)!.voiceSpeechUnavailable,
        );
      }
      return;
    }

    setState(() => _isListening = true);
    _animationController.forward();

    await _speechToText.listen(
      onResult: (result) {
        if (!mounted || !_isListening) return;
        setState(() {
          _lastWords = result.recognizedWords;
        });
      },
      localeId: null,
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 5),
    );
  }

  void _stopListeningAndProcess() async {
    if (!_isListening || _isProcessing) return;
    final words = _lastWords.trim();
    _isListening = false;

    if (mounted) {
      setState(() {
        if (words.isNotEmpty) {
          _isProcessing = true;
        }
      });
      if (words.isEmpty) {
        _animationController.reverse();
      }
    }

    await _speechToText.stop();

    if (!mounted || words.isEmpty) {
      if (mounted && _isProcessing) {
        setState(() => _isProcessing = false);
        _animationController.reverse();
      }
      return;
    }
    if (!_isAuthorized()) {
      if (mounted) {
        setState(() => _isProcessing = false);
        _animationController.reverse();
      }
      return;
    }

    try {
      final dataSource = ref.read(remoteCVDataSourceProvider);
      final result = await dataSource.parseEntity(
        text: words,
        entityType: widget.entityType,
      );
      if (mounted) {
        widget.onParsed(result);
      }
    } catch (e) {
      if (mounted) {
        CustomSnackBar.showError(
          context,
          AppLocalizations.of(context)!.voiceParseError,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
        _animationController.reverse();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return LayoutBuilder(
      builder: (context, constraints) {
        return AnimatedBuilder(
          animation: _expansionAnimation,
          builder: (context, child) {
            final double compactWidth = widget.isCompact ? 130.0 : 160.0;
            final double expandedWidth = constraints.hasBoundedWidth
                ? constraints.maxWidth
                : (MediaQuery.sizeOf(context).width - 48).clamp(
                    compactWidth,
                    360.0,
                  );
            final double currentWidth = lerpDouble(
              compactWidth,
              expandedWidth,
              _expansionAnimation.value,
            )!;

            final colorScheme = Theme.of(context).colorScheme;

            return GestureDetector(
              onTap: _isProcessing
                  ? null
                  : (_isListening ? _stopListeningAndProcess : _startListening),
              child: Container(
                width: currentWidth,
                height: 48,
                decoration: BoxDecoration(
                  color: Color.lerp(
                    colorScheme.surface,
                    colorScheme.inverseSurface,
                    _expansionAnimation.value,
                  ),
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(
                    color: Color.lerp(
                      colorScheme.outlineVariant,
                      colorScheme.onSurface.withValues(alpha: 0.1),
                      _expansionAnimation.value,
                    )!,
                    width: 1.5,
                  ),
                  boxShadow: _isListening
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : null,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (_expansionAnimation.value > 0.5)
                      _isProcessing
                          ? TypewriterText(
                              strings: [
                                l10n.voiceProcessing,
                                l10n.voiceAnalyzing,
                                l10n.voiceAlmostDone,
                              ],
                              style: TextStyle(
                                color: colorScheme.onInverseSurface,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            )
                          : ShaderMask(
                              shaderCallback: (Rect bounds) {
                                return const LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                  colors: [
                                    Colors.transparent,
                                    Colors.black,
                                    Colors.black,
                                    Colors.transparent,
                                  ],
                                  stops: [0.0, 0.35, 0.65, 1.0],
                                ).createShader(bounds);
                              },
                              blendMode: BlendMode.dstIn,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 45,
                                ),
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  reverse: true,
                                  child: Text(
                                    _lastWords.isEmpty
                                        ? l10n.voiceListening
                                        : _lastWords,
                                    style: TextStyle(
                                      color: colorScheme.onInverseSurface,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                ),
                              ),
                            )
                    else
                      Opacity(
                        opacity:
                            1.0 -
                            (_expansionAnimation.value * 2).clamp(0.0, 1.0),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.mic_none_rounded,
                              color: colorScheme.onSurfaceVariant,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                l10n.voiceUseSuara,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                                style: TextStyle(
                                  color: colorScheme.onSurface,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  letterSpacing: -0.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    Positioned(
                      right: lerpDouble(
                        (currentWidth / 2) - (widget.isCompact ? 40 : 60),
                        12,
                        _expansionAnimation.value,
                      ),
                      child:
                          Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _isListening
                                      ? colorScheme.onInverseSurface
                                      : Colors.transparent,
                                ),
                                child: Center(
                                  child: _isProcessing
                                      ? const SizedBox(
                                          width: 14,
                                          height: 14,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : (_isListening
                                            ? null
                                            : const SizedBox.shrink()),
                                ),
                              )
                              .animate(target: _isListening ? 1 : 0)
                              .scale(
                                begin: const Offset(0.0, 0.0),
                                end: const Offset(1.0, 1.0),
                                duration: 300.ms,
                                curve: Curves.easeOutBack,
                              ),
                    ),

                    if (_isListening)
                      Positioned(
                        right: 12,
                        child:
                            Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: colorScheme.onInverseSurface,
                                      width: 2,
                                    ),
                                  ),
                                )
                                .animate(onPlay: (c) => c.repeat())
                                .scale(
                                  begin: const Offset(1.0, 1.0),
                                  end: const Offset(2.0, 2.0),
                                  duration: 1.seconds,
                                )
                                .fadeOut(),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
