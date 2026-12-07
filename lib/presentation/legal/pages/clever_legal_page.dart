import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:clever/l10n/generated/app_localizations.dart';

import '../../../core/services/feedback_service.dart';
import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_motion.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../common/widgets/clever/clever_button.dart';
import '../../common/widgets/clever/clever_progress_bar.dart';
import '../../common/widgets/clever/clever_sheet.dart';
import '../../common/widgets/clever_page_scaffold.dart';
import '../data/clever_legal_doc.dart';
import '../data/legal_doc_data.dart';

/// Legal slide deck (Figma "Legal — Privacy & Terms (v1.0 - DRAFT)"):
/// one swipeable page per document section with a hand-drawn doodle,
/// progress bar + dots, a full-document reader sheet opening at the
/// tapped section, and a link to the other document.
class CleverLegalPage extends StatefulWidget {
  const CleverLegalPage({super.key, required this.doc});

  final CleverLegalDoc doc;

  @override
  State<CleverLegalPage> createState() => _CleverLegalPageState();
}

class _CleverLegalPageState extends State<CleverLegalPage> {
  late PageController _controller;
  late CleverLegalDoc _doc;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _doc = widget.doc;
    _controller = PageController();
  }

  @override
  void didUpdateWidget(CleverLegalPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.doc != widget.doc) {
      _doc = widget.doc;
      _currentPage = 0;
      if (_controller.hasClients) {
        _controller.jumpToPage(0);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  CleverLegalDoc get _other => _doc == CleverLegalDoc.privacy
      ? CleverLegalDoc.terms
      : CleverLegalDoc.privacy;

  void _switchDoc() {
    setState(() {
      _doc = _other;
      _currentPage = 0;
    });
    if (_controller.hasClients) {
      _controller.jumpToPage(0);
    }
  }

  void _jumpToPage(int index) {
    if (!_controller.hasClients) return;
    _controller.animateToPage(
      index,
      duration: CleverMotion.transition,
      curve: CleverMotion.transitionCurve,
    );
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  void _openReader(int sectionNumber) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _LegalReaderSheet(
        doc: buildLegalDoc(l10n, _doc),
        initialSection: sectionNumber,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final docData = buildLegalDoc(l10n, _doc);
    final docLabel = _doc == CleverLegalDoc.privacy
        ? l10n.legalPrivacyDocName
        : l10n.legalTermsDocName;
    final switchLabel = _doc == CleverLegalDoc.privacy
        ? l10n.legalSwitchToTerms
        : l10n.legalSwitchToPrivacy;
    final safeIndex = _currentPage.clamp(0, docData.sections.length - 1);
    final currentSection = docData.sections[safeIndex];

    return CleverPageScaffold(
      title: docLabel.toLowerCase(),
      showBack: true,
      background: const Stack(
        fit: StackFit.expand,
        children: [
          Positioned(top: -174, left: 30, child: _Glow()),
          Positioned(top: 463, left: -318, child: _Glow()),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              CleverSpacing.space24,
              CleverSpacing.space16,
              CleverSpacing.space24,
              0,
            ),
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final rawPage = _controller.hasClients &&
                        _controller.position.hasContentDimensions
                    ? (_controller.page ?? safeIndex.toDouble())
                    : safeIndex.toDouble();
                final progress =
                    ((rawPage + 1) / docData.sections.length).clamp(0.0, 1.0);
                return CleverProgressBar(
                  index: safeIndex + 1,
                  total: docData.sections.length,
                  progress: progress,
                  height: 5,
                  trackColor: Colors.white.withValues(alpha: 0.62),
                  fillColor: CleverColors.textLink,
                  labelText: '${_two(safeIndex + 1)}/${docData.sections.length}',
                  labelStyle: CleverTypography.micro,
                );
              },
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: docData.sections.length,
              onPageChanged: (index) {
                if (_currentPage != index) {
                  CleverFeedback.selection();
                  setState(() => _currentPage = index);
                }
              },
              itemBuilder: (context, index) {
                final section = docData.sections[index];
                return _SlideContent(
                  docLabel: docLabel,
                  section: section,
                );
              },
            ),
          ),
        ],
      ),
      bottomBarPadding: const EdgeInsets.fromLTRB(
        CleverSpacing.space24,
        CleverSpacing.space8,
        CleverSpacing.space24,
        CleverSpacing.space16,
      ),
      bottomBar: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PageDots(
            total: docData.sections.length,
            activeIndex: safeIndex,
            onSelect: _jumpToPage,
          ),
          const SizedBox(height: CleverSpacing.space12),
          CleverButton(
            label: l10n.legalReadFull,
            labelStyle: CleverTypography.bodyStrong,
            onTap: () => _openReader(currentSection.number),
          ),
          const SizedBox(height: CleverSpacing.space12),
          Center(
            child: TapFeedback.scale(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _switchDoc,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  child: Text(
                    switchLabel,
                    style: CleverTypography.label.copyWith(
                      color: CleverColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: CleverSpacing.space4),
          Center(
            child: Text(
              docData.versionLine,
              style: CleverTypography.micro.copyWith(
                color: CleverColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: 334,
        height: 336,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              Color(0x66014BAA), // royalBlue @ 40%
              Color(0x45EEEBDA), // vanilla @ 27%
            ],
          ),
        ),
      ),
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({
    required this.total,
    required this.activeIndex,
    required this.onSelect,
  });

  final int total;
  final int activeIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < total; i++)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onSelect(i),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 8),
              child: AnimatedContainer(
                duration: CleverMotion.transition,
                curve: CleverMotion.transitionCurve,
                width: i == activeIndex ? 18 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: i == activeIndex
                      ? CleverColors.textPrimary
                      : CleverColors.textPrimary.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _SlideContent extends StatelessWidget {
  const _SlideContent({
    required this.docLabel,
    required this.section,
  });

  final String docLabel;
  final LegalSectionData section;

  String _two(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return LayoutBuilder(
      builder: (context, constraints) {
        final doodleMaxSize = constraints.maxHeight < 300 ? 120.0 : 192.0;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            CleverSpacing.space24,
            20,
            CleverSpacing.space24,
            CleverSpacing.space12,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight:
                  (constraints.maxHeight - 32).clamp(0.0, double.infinity),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${docLabel.toUpperCase()}  ·  ${l10n.legalSectionWord.toUpperCase()} ${_two(section.number)}',
                      style: CleverTypography.micro.copyWith(
                        color: CleverColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      section.slideTitle,
                      style: CleverTypography.h3.copyWith(
                        color: CleverColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      section.summary,
                      style: CleverTypography.bodySm.copyWith(
                        color: CleverColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(top: CleverSpacing.space16),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: doodleMaxSize,
                        maxHeight: doodleMaxSize,
                      ),
                      child: Image.asset(
                        section.doodle,
                        cacheWidth: 576,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Full-document bottom sheet (Figma "Legal / Reader Sheet"): every section
/// of the document, uncut, in order — opened at the section whose slide
/// raised the CTA.
class _LegalReaderSheet extends StatefulWidget {
  const _LegalReaderSheet({required this.doc, required this.initialSection});

  final LegalDocData doc;
  final int initialSection;

  @override
  State<_LegalReaderSheet> createState() => _LegalReaderSheetState();
}

class _LegalReaderSheetState extends State<_LegalReaderSheet> {
  final GlobalKey _targetKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final targetContext = _targetKey.currentContext;
      if (targetContext != null && mounted) {
        Scrollable.ensureVisible(
          targetContext,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final docLabel = widget.doc.doc == CleverLegalDoc.privacy
        ? l10n.legalPrivacyDocName
        : l10n.legalTermsDocName;

    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) => Container(
        decoration: const BoxDecoration(
          color: CleverColors.surfaceOnDark,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(CleverRadius.sheet),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: CleverSpacing.space12),
              child: CleverSheetHandle(
                color: CleverColors.textPrimary.withValues(alpha: 0.15),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          docLabel,
                          style: CleverTypography.h4.copyWith(
                            color: CleverColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.doc.versionLine,
                          style: CleverTypography.micro.copyWith(
                            color: CleverColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).maybePop(),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: CleverColors.textPrimary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        color: CleverColors.textOnDark,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: CleverColors.borderSubtle),
            Expanded(
              child: SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 48),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final section in widget.doc.sections)
                      _ReaderSection(
                        key: section.number == widget.initialSection
                            ? _targetKey
                            : null,
                        section: section,
                        sectionWord: l10n.legalSectionWord,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReaderSection extends StatelessWidget {
  const _ReaderSection({super.key, required this.section, required this.sectionWord});

  final LegalSectionData section;
  final String sectionWord;

  String _two(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: CleverSpacing.space32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${sectionWord.toUpperCase()} ${_two(section.number)}  ·  ${section.label.toUpperCase()}',
            style: CleverTypography.micro.copyWith(
              color: CleverColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            section.title,
            style: CleverTypography.h3.copyWith(
              color: CleverColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          for (final block in section.blocks) _Block(block: block),
        ],
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.block});

  final LegalBlock block;

  @override
  Widget build(BuildContext context) {
    final body = switch (block) {
      LegalParagraph(:final text) => Text(
          text,
          style: CleverTypography.bodySm.copyWith(
            color: CleverColors.textPrimary,
          ),
        ),
      LegalSubheading(:final text) => Padding(
          padding: const EdgeInsets.only(top: CleverSpacing.space16, bottom: 8),
          child: Text(
            text,
            style: CleverTypography.h4.copyWith(color: CleverColors.textPrimary),
          ),
        ),
      LegalList(:final items, :final ordered) => Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < items.length; i++)
                _ListItem(
                  item: items[i],
                  ordered: ordered,
                  index: i + 1,
                ),
            ],
          ),
        ),
      LegalCallout(:final title, :final body) => Padding(
          padding: const EdgeInsets.only(top: CleverSpacing.space16),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: CleverColors.bgAction,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: CleverTypography.labelWeight(FontWeight.w500).copyWith(
                    color: CleverColors.textOnDark,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  body,
                  style: CleverTypography.caption.copyWith(
                    color: CleverColors.textOnDark,
                  ),
                ),
              ],
            ),
          ),
        ),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: body,
    );
  }
}

class _ListItem extends StatelessWidget {
  const _ListItem({
    required this.item,
    required this.ordered,
    required this.index,
  });

  final LegalListItem item;
  final bool ordered;
  final int index;

  static TextStyle _bodySmSemiBold(Color color) => GoogleFonts.inter(
    fontSize: 15,
    height: 22 / 15,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.15,
    color: color,
  );

  @override
  Widget build(BuildContext context) {
    final lead = ordered ? '$index.' : null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (ordered)
            Text(
              lead!,
              style: _bodySmSemiBold(CleverColors.bgAction),
            )
          else
            Container(
              width: 6,
              height: 6,
              margin: const EdgeInsets.only(top: 8, right: 10),
              decoration: const BoxDecoration(
                color: CleverColors.bgAction,
                shape: BoxShape.circle,
              ),
            ),
          SizedBox(width: ordered ? 8 : 0),
          Expanded(
            child: item.detail == null
                ? Text(
                    item.term,
                    style: CleverTypography.bodySm.copyWith(
                      color: CleverColors.textPrimary,
                    ),
                  )
                : Text.rich(
                    TextSpan(
                      text: '${item.term}\n',
                      style: _bodySmSemiBold(CleverColors.textPrimary),
                      children: [
                        TextSpan(
                          text: item.detail,
                          style: CleverTypography.bodySm.copyWith(
                            color: CleverColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
