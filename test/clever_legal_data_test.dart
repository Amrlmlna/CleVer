import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:clever/presentation/legal/data/clever_legal_doc.dart';
import 'package:clever/presentation/legal/data/legal_doc_data.dart';

/// Data-integrity guard for the legal documents: sections contiguous,
/// copy non-empty, and every referenced doodle ships in the repo. The deck
/// renders one slide per section and the reader renders every block — a
/// broken entry would silently blank a slide or a chapter.
void main() {
  for (final doc in [kPrivacyDoc, kTermsDoc]) {
    group('legal doc ${doc.doc.name}', () {
      test('sections are numbered 1..N with copy and assets', () {
        for (var i = 0; i < doc.sections.length; i++) {
          final s = doc.sections[i];
          expect(s.number, i + 1, reason: 'section ${i + 1} numbering');
          expect(s.title, isNotEmpty);
          expect(s.slideTitle, isNotEmpty);
          expect(s.summary, isNotEmpty);
          expect(s.label, isNotEmpty);
          expect(s.blocks, isNotEmpty, reason: 'section ${s.number} blocks');
          expect(File(s.doodle).existsSync(), isTrue,
              reason: 'missing doodle asset ${s.doodle}');
        }
      });

      test('expected section count (privacy 12, terms 13)', () {
        expect(
          doc.sections.length,
          doc.doc == CleverLegalDoc.privacy ? 12 : 13,
        );
      });
    });
  }
}
