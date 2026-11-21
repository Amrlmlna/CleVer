import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';
import 'package:clever/l10n/generated/app_localizations.dart';

import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_dimensions.dart';
import '../../../core/theme/clever/clever_typography.dart';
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

  @override
  void initState() {
    super.initState();
    _doc = widget.doc;
    _controller = PageController();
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
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => CleverLegalPage(doc: _other)),
    );
  }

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

    return Scaffold(
      backgroundColor: CleverColors.bgCanvas,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Decorative royal-blue radial glows (Figma "Gradient glow").
          const Positioned(top: -174, left: 30, child: _Glow()),
          const Positioned(top: 463, left: -318, child: _Glow()),
          SafeArea(
            bottom: false,
            child: PageView.builder(
              controller: _controller,
              itemCount: docData.sections.length,
              itemBuilder: (context, index) {
                final section = docData.sections[index];
                return _Slide(
                  docLabel: docLabel,
                  section: section,
                  total: docData.sections.length,
                  versionLine: docData.versionLine,
                  switchLabel: switchLabel,
                  onSwitchDoc: _switchDoc,
                  onReadFull: () => _openReader(section.number),
                );
              },
            ),
          ),
          // The design frames carry no exit control; pushed pages must
          // still offer one (ported from the pages this replaces).
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: CleverColors.textPrimary,
                      size: 20,
                    ),
                  ),
                  const Spacer(),
                ],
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

class _Slide extends StatelessWidget {
  const _Slide({
    required this.docLabel,
    required this.section,
    required this.total,
    required this.versionLine,
    required this.switchLabel,
    required this.onSwitchDoc,
    required this.onReadFull,
  });

  final String docLabel;
  final LegalSectionData section;
  final int total;
  final String versionLine;
  final String switchLabel;
  final VoidCallback onSwitchDoc;
  final VoidCallback onReadFull;

  String _two(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pageIndex = section.number - 1;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    // Scroll-safe slide: the Figma rhythm is preserved on tall screens,
    // and small screens scroll instead of overflowing the Column.
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: IntrinsicHeight(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 66),
                // Progress bar + counter (Figma ProgressBar).
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: [
                      Expanded(
                        child: Stack(
                          alignment: Alignment.centerLeft,
                          children: [
                            Container(
                              height: 5,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.62),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                            FractionallySizedBox(
                              widthFactor: section.number / total,
                              child: Container(
                                height: 5,
                                decoration: BoxDecoration(
                                  color: CleverColors.textLink,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${_two(section.number)}/$total',
                        style: CleverTypography.micro.copyWith(
                          color: CleverColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                // Eyebrow + title + summary (Figma Texts).
                Padding(
                  padding: const EdgeInsets.fromLTRB(31, 40, 31, 0),
                  child: Column(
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
                ),
                // Doodle (Figma Visual), flexible so the bottom block
                // stays anchored like the Figma frame.
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Image.asset(
                        section.doodle,
                        width: 192,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
                // Page dots (Figma Group 21).
                Padding(
                  padding: const EdgeInsets.only(bottom: 28),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < total; i++)
                        Container(
                          width: i == pageIndex ? 18 : 6,
                          height: 6,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            color: CleverColors.textPrimary,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                    ],
                  ),
                ),
                // CTA pill (Figma "Baca dokumen lengkap").
                Center(
                  child: TapFeedback.scale(
                    child: GestureDetector(
                      onTap: onReadFull,
                      child: Container(
                        height: 58,
                        constraints: const BoxConstraints(minWidth: 209),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: CleverColors.textPrimary,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Text(
                          l10n.legalReadFull,
                          style: CleverTypography.bodyStrong.copyWith(
                            color: CleverColors.textOnDark,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Switch-document link.
                Padding(
                  padding: const EdgeInsets.only(top: 28),
                  child: Center(
                    child: TapFeedback.scale(
                      child: GestureDetector(
                        onTap: onSwitchDoc,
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
                Padding(
                  padding: EdgeInsets.fromLTRB(0, 30, 0, 16 + bottomInset),
                  child: Center(
                    child: Text(
                      versionLine,
                      style: CleverTypography.micro.copyWith(
                        color: CleverColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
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
              child: Center(
                child: Container(
                  width: 47,
                  height: 4,
                  decoration: BoxDecoration(
                    color: CleverColors.textPrimary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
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
              style: CleverTypography.bodySm.copyWith(
                color: CleverColors.bgAction,
                fontWeight: FontWeight.w600,
              ),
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
                      style: CleverTypography.bodySm.copyWith(
                        color: CleverColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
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
