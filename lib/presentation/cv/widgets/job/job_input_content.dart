import 'dart:async';
import 'package:flutter/material.dart';

import 'job_input_hero_card.dart';
import 'job_description_field.dart';
import 'job_tailoring_options_section.dart';
import 'job_output_language_selector.dart';

/// The form body under the header: position/company fields, job detail,
/// output language, tailoring options. The typewriter hint cycles through
/// example positions until the user starts typing.
class JobInputContent extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController titleController;
  final TextEditingController companyController;
  final TextEditingController descController;

  const JobInputContent({
    super.key,
    required this.formKey,
    required this.titleController,
    required this.companyController,
    required this.descController,
  });

  @override
  State<JobInputContent> createState() => _JobInputContentState();
}

class _JobInputContentState extends State<JobInputContent> {
  final ValueNotifier<String> _hintText = ValueNotifier<String>('');
  int _currentStringIndex = 0;
  int _charIndex = 0;
  bool _isDeleting = false;
  Timer? _typingTimer;
  Timer? _pauseTimer;

  static const List<String> _jobExamples = [
    'Barista',
    'Software Engineer',
    'Social Media Specialist',
    'Project Manager',
    'Graphic Designer',
    'Data Analyst',
  ];

  @override
  void initState() {
    super.initState();
    widget.titleController.addListener(_syncTypingAnimation);
    _syncTypingAnimation();
  }

  @override
  void didUpdateWidget(covariant JobInputContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.titleController != widget.titleController) {
      oldWidget.titleController.removeListener(_syncTypingAnimation);
      widget.titleController.addListener(_syncTypingAnimation);
      _syncTypingAnimation();
    }
  }

  @override
  void dispose() {
    widget.titleController.removeListener(_syncTypingAnimation);
    _stopTypingAnimation();
    _hintText.dispose();
    super.dispose();
  }

  void _syncTypingAnimation() {
    if (widget.titleController.text.isNotEmpty) {
      _stopTypingAnimation();
    } else if (_typingTimer == null && _pauseTimer == null) {
      _startTypingAnimation();
    }
  }

  void _stopTypingAnimation() {
    _typingTimer?.cancel();
    _typingTimer = null;
    _pauseTimer?.cancel();
    _pauseTimer = null;
  }

  void _startTypingAnimation() {
    _typingTimer?.cancel();
    _typingTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!mounted || widget.titleController.text.isNotEmpty) {
        _stopTypingAnimation();
        return;
      }

      final currentString = _jobExamples[_currentStringIndex];

      if (_isDeleting) {
        if (_charIndex > 0) {
          _charIndex--;
        } else {
          _isDeleting = false;
          _currentStringIndex =
              (_currentStringIndex + 1) % _jobExamples.length;
        }
      } else {
        if (_charIndex < currentString.length) {
          _charIndex++;
        } else {
          _isDeleting = true;
        }
      }

      if (_charIndex == currentString.length && !_isDeleting) {
        _typingTimer?.cancel();
        _typingTimer = null;
        _pauseTimer?.cancel();
        _pauseTimer = Timer(const Duration(seconds: 2), () {
          _pauseTimer = null;
          if (mounted && widget.titleController.text.isEmpty) {
            _isDeleting = true;
            _startTypingAnimation();
          }
        });
      } else {
        _hintText.value = currentString.substring(0, _charIndex);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Form(
        key: widget.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ValueListenableBuilder<String>(
              valueListenable: _hintText,
              builder: (context, hintText, _) => JobInputHeroCard(
                controller: widget.titleController,
                companyController: widget.companyController,
                hintText: hintText,
              ),
            ),
            const SizedBox(height: 24),
            JobDescriptionField(controller: widget.descController),
            const SizedBox(height: 24),
            const JobOutputLanguageSelector(),
            const SizedBox(height: 24),
            const JobTailoringOptionsSection(),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
