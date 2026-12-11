import 'dart:io';

import 'package:flutter/material.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:clever/presentation/legal/data/clever_legal_doc.dart';
import 'package:clever/presentation/legal/data/legal_doc_data.dart';

/// Data-integrity guard for the legal documents: sections contiguous,
/// copy non-empty in BOTH locales, and every referenced doodle ships in
/// the repo. The deck renders one slide per section and the reader renders
/// every block — a broken entry would silently blank a slide or a chapter.
void main() {
  for (final locale in [const Locale('en'), const Locale('id')]) {
    final l10n = lookupAppLocalizations(locale);

    for (final doc in [CleverLegalDoc.privacy, CleverLegalDoc.terms]) {
      group('legal doc ${doc.name} (${locale.languageCode})', () {
        final data = buildLegalDoc(l10n, doc);

        test('sections are numbered 1..N with copy and assets', () {
          for (var i = 0; i < data.sections.length; i++) {
            final s = data.sections[i];
            expect(s.number, i + 1, reason: 'section ${i + 1} numbering');
            expect(s.title, isNotEmpty);
            expect(s.slideTitle, isNotEmpty);
            expect(s.summary, isNotEmpty);
            expect(s.label, isNotEmpty);
            expect(s.blocks, isNotEmpty, reason: 'section ${s.number} blocks');
            expect(File(s.doodle).existsSync(), isTrue,
                reason: 'missing doodle asset ${s.doodle}');
            for (final block in s.blocks) {
              switch (block) {
                case LegalParagraph(:final text):
                  expect(text, isNotEmpty, reason: 'section ${s.number} paragraph');
                case LegalSubheading(:final text):
                  expect(text, isNotEmpty, reason: 'section ${s.number} subheading');
                case LegalList(:final items):
                  expect(items, isNotEmpty, reason: 'section ${s.number} list');
                  for (final item in items) {
                    expect(item.term, isNotEmpty);
                  }
                case LegalCallout(:final title, :final body):
                  expect(title, isNotEmpty);
                  expect(body, isNotEmpty);
              }
            }
          }
        });

        test('expected section count (privacy 12, terms 13)', () {
          expect(
            data.sections.length,
            doc == CleverLegalDoc.privacy ? 12 : 13,
          );
        });

        test('arb key parity: en and id render the same structure', () {
          final other = lookupAppLocalizations(
            Locale(locale.languageCode == 'en' ? 'id' : 'en'),
          );
          final otherData = buildLegalDoc(other, doc);
          expect(otherData.sections.length, data.sections.length);
          for (var i = 0; i < data.sections.length; i++) {
            expect(otherData.sections[i].blocks.length,
                data.sections[i].blocks.length,
                reason: 'section ${i + 1} block count parity');
          }
        });
      });
    }
  }
}
