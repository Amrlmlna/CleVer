  import 'package:clever/l10n/generated/app_localizations.dart';

import 'clever_legal_doc.dart';

/// One visual block of the full-text reader.
sealed class LegalBlock {
  const LegalBlock();
}

class LegalParagraph extends LegalBlock {
  const LegalParagraph(this.text);
  final String text;
}

class LegalSubheading extends LegalBlock {
  const LegalSubheading(this.text);
  final String text;
}

/// Bullet/numbered list. Items may carry a bold lead term (split at the
/// first colon/period in the source copy).
class LegalList extends LegalBlock {
  const LegalList({required this.ordered, required this.items});
  final bool ordered;
  final List<LegalListItem> items;
}

class LegalListItem {
  const LegalListItem(this.term, this.detail);
  final String term;
  final String? detail;
}

class LegalCallout extends LegalBlock {
  const LegalCallout(this.title, this.body);
  final String title;
  final String body;
}

/// One numbered section of a document: appears as a deck slide
/// ([slideTitle] + [summary] + [doodle]) and as a reader chapter
/// ([label] + [title] + [blocks]).
class LegalSectionData {
  const LegalSectionData({
    required this.number,
    required this.label,
    required this.title,
    required this.slideTitle,
    required this.summary,
    required this.doodle,
    required this.blocks,
  });

  final int number;

  /// Short name shown in the reader eyebrow ("BAGIAN 08 · RETENSI").
  final String label;

  /// Full section title in the reader.
  final String title;

  /// Punchier deck title (differs from [title] on several sections).
  final String slideTitle;

  /// One-paragraph deck summary.
  final String summary;

  /// Hand-drawn doodle asset under assets/images/legal/. The 10 derived
  /// terms slides reuse privacy doodles until they are designed in Figma.
  final String doodle;

  final List<LegalBlock> blocks;
}

class LegalDocData {
  const LegalDocData({
    required this.doc,
    required this.versionLine,
    required this.sections,
  });

  final CleverLegalDoc doc;
  final String versionLine;
  final List<LegalSectionData> sections;
}

/// Builds the document from arb keys — every string of the legal reader is
/// localized (en + id). The id values carry the Figma "Legal — Full Text
/// (v1.0)" copy verbatim; the doc itself notes the Indonesian version is
/// the binding one, so the en values are a courtesy translation.
const String _kDoodle = 'assets/images/legal/';

LegalListItem _item(String term, String? detail) =>
    LegalListItem(term, detail);

LegalDocData buildLegalDoc(AppLocalizations l10n, CleverLegalDoc doc) {
  if (doc == CleverLegalDoc.privacy) {
    return LegalDocData(
      doc: doc,
      versionLine: l10n.legalVersionLine,
      sections: [
        LegalSectionData(
          number: 1,
          label: l10n.legalPrivacy01Label,
          title: l10n.legalPrivacy01Title,
          slideTitle: l10n.legalPrivacy01SlideTitle,
          summary: l10n.legalPrivacy01Summary,
          doodle: '${_kDoodle}legal_privacy_01.png',
          blocks: [
            LegalParagraph(l10n.legalPrivacy01Body1),
            LegalParagraph(l10n.legalPrivacy01Body2),
            LegalParagraph(l10n.legalPrivacy01Body3),
            LegalParagraph(l10n.legalPrivacy01Body4),
          ],
        ),
        LegalSectionData(
          number: 2,
          label: l10n.legalPrivacy02Label,
          title: l10n.legalPrivacy02Title,
          slideTitle: l10n.legalPrivacy02SlideTitle,
          summary: l10n.legalPrivacy02Summary,
          doodle: '${_kDoodle}legal_privacy_02.png',
          blocks: [
            LegalParagraph(l10n.legalPrivacy02Body1),
            LegalParagraph(l10n.legalPrivacy02Body2),
            LegalParagraph(l10n.legalPrivacy02Body3),
            LegalParagraph(l10n.legalPrivacy02Body4),
          ],
        ),
        LegalSectionData(
          number: 3,
          label: l10n.legalPrivacy03Label,
          title: l10n.legalPrivacy03Title,
          slideTitle: l10n.legalPrivacy03SlideTitle,
          summary: l10n.legalPrivacy03Summary,
          doodle: '${_kDoodle}legal_privacy_03.png',
          blocks: [
            LegalSubheading(l10n.legalPrivacy03Head1),
            LegalList(ordered: false, items: [
              _item(l10n.legalPrivacy03List1Item1,
                  l10n.legalPrivacy03List1Item1Detail),
              _item(l10n.legalPrivacy03List1Item2,
                  l10n.legalPrivacy03List1Item2Detail),
              _item(l10n.legalPrivacy03List1Item3,
                  l10n.legalPrivacy03List1Item3Detail),
              _item(l10n.legalPrivacy03List1Item4,
                  l10n.legalPrivacy03List1Item4Detail),
              _item(l10n.legalPrivacy03List1Item5,
                  l10n.legalPrivacy03List1Item5Detail),
              _item(l10n.legalPrivacy03List1Item6,
                  l10n.legalPrivacy03List1Item6Detail),
            ]),
            LegalSubheading(l10n.legalPrivacy03Head2),
            LegalList(ordered: false, items: [
              _item(l10n.legalPrivacy03List2Item1,
                  l10n.legalPrivacy03List2Item1Detail),
              _item(l10n.legalPrivacy03List2Item2,
                  l10n.legalPrivacy03List2Item2Detail),
              _item(l10n.legalPrivacy03List2Item3,
                  l10n.legalPrivacy03List2Item3Detail),
              _item(l10n.legalPrivacy03List2Item4,
                  l10n.legalPrivacy03List2Item4Detail),
              _item(l10n.legalPrivacy03List2Item5,
                  l10n.legalPrivacy03List2Item5Detail),
            ]),
            LegalSubheading(l10n.legalPrivacy03Head3),
            LegalList(ordered: false, items: [
              _item(l10n.legalPrivacy03List3Item1,
                  l10n.legalPrivacy03List3Item1Detail),
              _item(l10n.legalPrivacy03List3Item2,
                  l10n.legalPrivacy03List3Item2Detail),
              _item(l10n.legalPrivacy03List3Item3,
                  l10n.legalPrivacy03List3Item3Detail),
            ]),
            LegalSubheading(l10n.legalPrivacy03Head4),
            LegalParagraph(l10n.legalPrivacy03Body1),
          ],
        ),
        LegalSectionData(
          number: 4,
          label: l10n.legalPrivacy04Label,
          title: l10n.legalPrivacy04Title,
          slideTitle: l10n.legalPrivacy04SlideTitle,
          summary: l10n.legalPrivacy04Summary,
          doodle: '${_kDoodle}legal_privacy_04.png',
          blocks: [
            LegalParagraph(l10n.legalPrivacy04Body1),
            LegalList(ordered: false, items: [
              _item(l10n.legalPrivacy04List1Item1,
                  l10n.legalPrivacy04List1Item1Detail),
              _item(l10n.legalPrivacy04List1Item2,
                  l10n.legalPrivacy04List1Item2Detail),
              _item(l10n.legalPrivacy04List1Item3,
                  l10n.legalPrivacy04List1Item3Detail),
              _item(l10n.legalPrivacy04List1Item4,
                  l10n.legalPrivacy04List1Item4Detail),
              _item(l10n.legalPrivacy04List1Item5,
                  l10n.legalPrivacy04List1Item5Detail),
              _item(l10n.legalPrivacy04List1Item6,
                  l10n.legalPrivacy04List1Item6Detail),
              _item(l10n.legalPrivacy04List1Item7,
                  l10n.legalPrivacy04List1Item7Detail),
              _item(l10n.legalPrivacy04List1Item8,
                  l10n.legalPrivacy04List1Item8Detail),
              _item(l10n.legalPrivacy04List1Item9,
                  l10n.legalPrivacy04List1Item9Detail),
            ]),
            LegalParagraph(l10n.legalPrivacy04Body2),
            LegalParagraph(l10n.legalPrivacy04Body3),
          ],
        ),
        LegalSectionData(
          number: 5,
          label: l10n.legalPrivacy05Label,
          title: l10n.legalPrivacy05Title,
          slideTitle: l10n.legalPrivacy05SlideTitle,
          summary: l10n.legalPrivacy05Summary,
          doodle: '${_kDoodle}legal_privacy_05.png',
          blocks: [
            LegalParagraph(l10n.legalPrivacy05Body1),
            LegalList(ordered: false, items: [
              _item(l10n.legalPrivacy05List1Item1,
                  l10n.legalPrivacy05List1Item1Detail),
              _item(l10n.legalPrivacy05List1Item2,
                  l10n.legalPrivacy05List1Item2Detail),
              _item(l10n.legalPrivacy05List1Item3,
                  l10n.legalPrivacy05List1Item3Detail),
              _item(l10n.legalPrivacy05List1Item4,
                  l10n.legalPrivacy05List1Item4Detail),
              _item(l10n.legalPrivacy05List1Item5,
                  l10n.legalPrivacy05List1Item5Detail),
              _item(l10n.legalPrivacy05List1Item6,
                  l10n.legalPrivacy05List1Item6Detail),
              _item(l10n.legalPrivacy05List1Item7,
                  l10n.legalPrivacy05List1Item7Detail),
            ]),
          ],
        ),
        LegalSectionData(
          number: 6,
          label: l10n.legalPrivacy06Label,
          title: l10n.legalPrivacy06Title,
          slideTitle: l10n.legalPrivacy06SlideTitle,
          summary: l10n.legalPrivacy06Summary,
          doodle: '${_kDoodle}legal_privacy_06.png',
          blocks: [
            LegalParagraph(l10n.legalPrivacy06Body1),
            LegalList(ordered: false, items: [
              _item(l10n.legalPrivacy06List1Item1,
                  l10n.legalPrivacy06List1Item1Detail),
              _item(l10n.legalPrivacy06List1Item2,
                  l10n.legalPrivacy06List1Item2Detail),
              _item(l10n.legalPrivacy06List1Item3,
                  l10n.legalPrivacy06List1Item3Detail),
              _item(l10n.legalPrivacy06List1Item4,
                  l10n.legalPrivacy06List1Item4Detail),
              _item(l10n.legalPrivacy06List1Item5,
                  l10n.legalPrivacy06List1Item5Detail),
              _item(l10n.legalPrivacy06List1Item6,
                  l10n.legalPrivacy06List1Item6Detail),
              _item(l10n.legalPrivacy06List1Item7,
                  l10n.legalPrivacy06List1Item7Detail),
              _item(l10n.legalPrivacy06List1Item8,
                  l10n.legalPrivacy06List1Item8Detail),
              _item(l10n.legalPrivacy06List1Item9,
                  l10n.legalPrivacy06List1Item9Detail),
              _item(l10n.legalPrivacy06List1Item10,
                  l10n.legalPrivacy06List1Item10Detail),
            ]),
            LegalParagraph(l10n.legalPrivacy06Body2),
            LegalParagraph(l10n.legalPrivacy06Body3),
          ],
        ),
        LegalSectionData(
          number: 7,
          label: l10n.legalPrivacy07Label,
          title: l10n.legalPrivacy07Title,
          slideTitle: l10n.legalPrivacy07SlideTitle,
          summary: l10n.legalPrivacy07Summary,
          doodle: '${_kDoodle}legal_privacy_07.png',
          blocks: [
            LegalParagraph(l10n.legalPrivacy07Body1),
            LegalParagraph(l10n.legalPrivacy07Body2),
            LegalParagraph(l10n.legalPrivacy07Body3),
            LegalParagraph(l10n.legalPrivacy07Body4),
          ],
        ),
        LegalSectionData(
          number: 8,
          label: l10n.legalPrivacy08Label,
          title: l10n.legalPrivacy08Title,
          slideTitle: l10n.legalPrivacy08SlideTitle,
          summary: l10n.legalPrivacy08Summary,
          doodle: '${_kDoodle}legal_privacy_08.png',
          blocks: [
            LegalList(ordered: false, items: [
              _item(l10n.legalPrivacy08List1Item1,
                  l10n.legalPrivacy08List1Item1Detail),
              _item(l10n.legalPrivacy08List1Item2,
                  l10n.legalPrivacy08List1Item2Detail),
              _item(l10n.legalPrivacy08List1Item3,
                  l10n.legalPrivacy08List1Item3Detail),
              _item(l10n.legalPrivacy08List1Item4,
                  l10n.legalPrivacy08List1Item4Detail),
              _item(l10n.legalPrivacy08List1Item5,
                  l10n.legalPrivacy08List1Item5Detail),
              _item(l10n.legalPrivacy08List1Item6,
                  l10n.legalPrivacy08List1Item6Detail),
              _item(l10n.legalPrivacy08List1Item7,
                  l10n.legalPrivacy08List1Item7Detail),
              _item(l10n.legalPrivacy08List1Item8,
                  l10n.legalPrivacy08List1Item8Detail),
              _item(l10n.legalPrivacy08List1Item9,
                  l10n.legalPrivacy08List1Item9Detail),
              _item(l10n.legalPrivacy08List1Item10,
                  l10n.legalPrivacy08List1Item10Detail),
            ]),
            LegalParagraph(l10n.legalPrivacy08Body1),
            LegalCallout(
              l10n.legalPrivacy08CalloutTitle,
              l10n.legalPrivacy08CalloutBody,
            ),
          ],
        ),
        LegalSectionData(
          number: 9,
          label: l10n.legalPrivacy09Label,
          title: l10n.legalPrivacy09Title,
          slideTitle: l10n.legalPrivacy09SlideTitle,
          summary: l10n.legalPrivacy09Summary,
          doodle: '${_kDoodle}legal_privacy_09.png',
          blocks: [
            LegalParagraph(l10n.legalPrivacy09Body1),
            LegalList(ordered: true, items: [
              _item(l10n.legalPrivacy09List1Item1, null),
              _item(l10n.legalPrivacy09List1Item2, null),
              _item(l10n.legalPrivacy09List1Item3, null),
              _item(l10n.legalPrivacy09List1Item4, null),
              _item(l10n.legalPrivacy09List1Item5, null),
              _item(l10n.legalPrivacy09List1Item6, null),
              _item(l10n.legalPrivacy09List1Item7, null),
              _item(l10n.legalPrivacy09List1Item8, null),
              _item(l10n.legalPrivacy09List1Item9, null),
            ]),
            LegalParagraph(l10n.legalPrivacy09Body2),
            LegalParagraph(l10n.legalPrivacy09Body3),
            LegalParagraph(l10n.legalPrivacy09Body4),
          ],
        ),
        LegalSectionData(
          number: 10,
          label: l10n.legalPrivacy10Label,
          title: l10n.legalPrivacy10Title,
          slideTitle: l10n.legalPrivacy10SlideTitle,
          summary: l10n.legalPrivacy10Summary,
          doodle: '${_kDoodle}legal_privacy_10.png',
          blocks: [
            LegalList(ordered: false, items: [
              _item(l10n.legalPrivacy10List1Item1, null),
              _item(l10n.legalPrivacy10List1Item2, null),
              _item(l10n.legalPrivacy10List1Item3, null),
              _item(l10n.legalPrivacy10List1Item4, null),
              _item(l10n.legalPrivacy10List1Item5, null),
            ]),
            LegalParagraph(l10n.legalPrivacy10Body1),
            LegalParagraph(l10n.legalPrivacy10Body2),
          ],
        ),
        LegalSectionData(
          number: 11,
          label: l10n.legalPrivacy11Label,
          title: l10n.legalPrivacy11Title,
          slideTitle: l10n.legalPrivacy11SlideTitle,
          summary: l10n.legalPrivacy11Summary,
          doodle: '${_kDoodle}legal_privacy_11.png',
          blocks: [
            LegalList(ordered: false, items: [
              _item(l10n.legalPrivacy11List1Item1, null),
              _item(l10n.legalPrivacy11List1Item2, null),
              _item(l10n.legalPrivacy11List1Item3, null),
              _item(l10n.legalPrivacy11List1Item4, null),
              _item(l10n.legalPrivacy11List1Item5, null),
            ]),
            LegalCallout(
              l10n.legalPrivacy11CalloutTitle,
              l10n.legalPrivacy11CalloutBody,
            ),
          ],
        ),
        LegalSectionData(
          number: 12,
          label: l10n.legalPrivacy12Label,
          title: l10n.legalPrivacy12Title,
          slideTitle: l10n.legalPrivacy12SlideTitle,
          summary: l10n.legalPrivacy12Summary,
          doodle: '${_kDoodle}legal_privacy_12.png',
          blocks: [
            LegalList(ordered: false, items: [
              _item(l10n.legalPrivacy12List1Item1, null),
              _item(l10n.legalPrivacy12List1Item2, null),
              _item(l10n.legalPrivacy12List1Item3, null),
              _item(l10n.legalPrivacy12List1Item4, null),
            ]),
            LegalParagraph(l10n.legalPrivacy12Body1),
            LegalSubheading(l10n.legalPrivacy12Head1),
            LegalList(ordered: false, items: [
              _item(l10n.legalPrivacy12List2Item1, null),
              _item(l10n.legalPrivacy12List2Item2, null),
              _item(l10n.legalPrivacy12List2Item3, null),
              _item(l10n.legalPrivacy12List2Item4, null),
            ]),
          ],
        ),
      ],
    );
  }

  return LegalDocData(
    doc: doc,
    versionLine: l10n.legalVersionLine,
    sections: [
      LegalSectionData(
        number: 1,
        label: l10n.legalTerms01Label,
        title: l10n.legalTerms01Title,
        slideTitle: l10n.legalTerms01SlideTitle,
        summary: l10n.legalTerms01Summary,
        doodle: '${_kDoodle}legal_terms_01.png',
        blocks: [
          LegalList(ordered: false, items: [
            _item(l10n.legalTerms01List1Item1, null),
            _item(l10n.legalTerms01List1Item2, null),
            _item(l10n.legalTerms01List1Item3, null),
            _item(l10n.legalTerms01List1Item4, null),
            _item(l10n.legalTerms01List1Item5, null),
          ]),
        ],
      ),
      LegalSectionData(
        number: 2,
        label: l10n.legalTerms02Label,
        title: l10n.legalTerms02Title,
        slideTitle: l10n.legalTerms02SlideTitle,
        summary: l10n.legalTerms02Summary,
        doodle: '${_kDoodle}legal_privacy_02.png',
        blocks: [
          LegalList(ordered: false, items: [
            _item(l10n.legalTerms02List1Item1, l10n.legalTerms02List1Item1Detail),
            _item(l10n.legalTerms02List1Item2, l10n.legalTerms02List1Item2Detail),
            _item(l10n.legalTerms02List1Item3, l10n.legalTerms02List1Item3Detail),
            _item(l10n.legalTerms02List1Item4, l10n.legalTerms02List1Item4Detail),
            _item(l10n.legalTerms02List1Item5, l10n.legalTerms02List1Item5Detail),
            _item(l10n.legalTerms02List1Item6, l10n.legalTerms02List1Item6Detail),
          ]),
        ],
      ),
      LegalSectionData(
        number: 3,
        label: l10n.legalTerms03Label,
        title: l10n.legalTerms03Title,
        slideTitle: l10n.legalTerms03SlideTitle,
        summary: l10n.legalTerms03Summary,
        doodle: '${_kDoodle}legal_terms_01.png',
        blocks: [
          LegalList(ordered: true, items: [
            _item(l10n.legalTerms03List1Item1, null),
            _item(l10n.legalTerms03List1Item2, null),
            _item(l10n.legalTerms03List1Item3, null),
            _item(l10n.legalTerms03List1Item4, null),
            _item(l10n.legalTerms03List1Item5, null),
          ]),
        ],
      ),
      LegalSectionData(
        number: 4,
        label: l10n.legalTerms04Label,
        title: l10n.legalTerms04Title,
        slideTitle: l10n.legalTerms04SlideTitle,
        summary: l10n.legalTerms04Summary,
        doodle: '${_kDoodle}legal_privacy_05.png',
        blocks: [
          LegalParagraph(l10n.legalTerms04Body1),
          LegalList(ordered: false, items: [
            _item(l10n.legalTerms04List1Item1, null),
            _item(l10n.legalTerms04List1Item2, null),
            _item(l10n.legalTerms04List1Item3, null),
            _item(l10n.legalTerms04List1Item4, null),
            _item(l10n.legalTerms04List1Item5, null),
          ]),
          LegalSubheading(l10n.legalTerms04Head1),
          LegalList(ordered: false, items: [
            _item(l10n.legalTerms04List2Item1, null),
            _item(l10n.legalTerms04List2Item2, null),
            _item(l10n.legalTerms04List2Item3, null),
            _item(l10n.legalTerms04List2Item4, null),
          ]),
          LegalParagraph(l10n.legalTerms04Body2),
        ],
      ),
      LegalSectionData(
        number: 5,
        label: l10n.legalTerms05Label,
        title: l10n.legalTerms05Title,
        slideTitle: l10n.legalTerms05SlideTitle,
        summary: l10n.legalTerms05Summary,
        doodle: '${_kDoodle}legal_privacy_01.png',
        blocks: [
          LegalList(ordered: true, items: [
            _item(l10n.legalTerms05List1Item1, null),
            _item(l10n.legalTerms05List1Item2, null),
            _item(l10n.legalTerms05List1Item3, null),
            _item(l10n.legalTerms05List1Item4, null),
            _item(l10n.legalTerms05List1Item5, null),
          ]),
        ],
      ),
      LegalSectionData(
        number: 6,
        label: l10n.legalTerms06Label,
        title: l10n.legalTerms06Title,
        slideTitle: l10n.legalTerms06SlideTitle,
        summary: l10n.legalTerms06Summary,
        doodle: '${_kDoodle}legal_terms_06.png',
        blocks: [
          LegalList(ordered: true, items: [
            _item(l10n.legalTerms06List1Item1, l10n.legalTerms06List1Item1Detail),
            _item(l10n.legalTerms06List1Item2, l10n.legalTerms06List1Item2Detail),
            _item(l10n.legalTerms06List1Item3, l10n.legalTerms06List1Item3Detail),
            _item(l10n.legalTerms06List1Item4, l10n.legalTerms06List1Item4Detail),
            _item(l10n.legalTerms06List1Item5, l10n.legalTerms06List1Item5Detail),
            _item(l10n.legalTerms06List1Item6, l10n.legalTerms06List1Item6Detail),
          ]),
        ],
      ),
      LegalSectionData(
        number: 7,
        label: l10n.legalTerms07Label,
        title: l10n.legalTerms07Title,
        slideTitle: l10n.legalTerms07SlideTitle,
        summary: l10n.legalTerms07Summary,
        doodle: '${_kDoodle}legal_privacy_03.png',
        blocks: [
          LegalParagraph(l10n.legalTerms07Body1),
          LegalList(ordered: true, items: [
            _item(l10n.legalTerms07List1Item1, l10n.legalTerms07List1Item1Detail),
            _item(l10n.legalTerms07List1Item2, l10n.legalTerms07List1Item2Detail),
            _item(l10n.legalTerms07List1Item3, l10n.legalTerms07List1Item3Detail),
            _item(l10n.legalTerms07List1Item4, l10n.legalTerms07List1Item4Detail),
          ]),
        ],
      ),
      LegalSectionData(
        number: 8,
        label: l10n.legalTerms08Label,
        title: l10n.legalTerms08Title,
        slideTitle: l10n.legalTerms08SlideTitle,
        summary: l10n.legalTerms08Summary,
        doodle: '${_kDoodle}legal_privacy_11.png',
        blocks: [
          LegalParagraph(l10n.legalTerms08Body1),
          LegalList(ordered: false, items: [
            _item(l10n.legalTerms08List1Item1, null),
            _item(l10n.legalTerms08List1Item2, null),
            _item(l10n.legalTerms08List1Item3, null),
            _item(l10n.legalTerms08List1Item4, null),
            _item(l10n.legalTerms08List1Item5, null),
            _item(l10n.legalTerms08List1Item6, null),
            _item(l10n.legalTerms08List1Item7, null),
            _item(l10n.legalTerms08List1Item8, null),
            _item(l10n.legalTerms08List1Item9, null),
          ]),
          LegalParagraph(l10n.legalTerms08Body2),
        ],
      ),
      LegalSectionData(
        number: 9,
        label: l10n.legalTerms09Label,
        title: l10n.legalTerms09Title,
        slideTitle: l10n.legalTerms09SlideTitle,
        summary: l10n.legalTerms09Summary,
        doodle: '${_kDoodle}legal_privacy_02.png',
        blocks: [
          LegalList(ordered: true, items: [
            _item(l10n.legalTerms09List1Item1, null),
            _item(l10n.legalTerms09List1Item2, null),
            _item(l10n.legalTerms09List1Item3, null),
            _item(l10n.legalTerms09List1Item4, null),
          ]),
        ],
      ),
      LegalSectionData(
        number: 10,
        label: l10n.legalTerms10Label,
        title: l10n.legalTerms10Title,
        slideTitle: l10n.legalTerms10SlideTitle,
        summary: l10n.legalTerms10Summary,
        doodle: '${_kDoodle}legal_privacy_12.png',
        blocks: [
          LegalList(ordered: true, items: [
            _item(l10n.legalTerms10List1Item1, null),
            _item(l10n.legalTerms10List1Item2, null),
            _item(l10n.legalTerms10List1Item3, null),
            _item(l10n.legalTerms10List1Item4, null),
          ]),
        ],
      ),
      LegalSectionData(
        number: 11,
        label: l10n.legalTerms11Label,
        title: l10n.legalTerms11Title,
        slideTitle: l10n.legalTerms11SlideTitle,
        summary: l10n.legalTerms11Summary,
        doodle: '${_kDoodle}legal_terms_11.png',
        blocks: [
          LegalList(ordered: true, items: [
            _item(l10n.legalTerms11List1Item1, null),
            _item(l10n.legalTerms11List1Item2, null),
            _item(l10n.legalTerms11List1Item3, null),
            _item(l10n.legalTerms11List1Item4, null),
            _item(l10n.legalTerms11List1Item5, null),
          ]),
        ],
      ),
      LegalSectionData(
        number: 12,
        label: l10n.legalTerms12Label,
        title: l10n.legalTerms12Title,
        slideTitle: l10n.legalTerms12SlideTitle,
        summary: l10n.legalTerms12Summary,
        doodle: '${_kDoodle}legal_privacy_04.png',
        blocks: [
          LegalList(ordered: true, items: [
            _item(l10n.legalTerms12List1Item1, null),
            _item(l10n.legalTerms12List1Item2, null),
            _item(l10n.legalTerms12List1Item3, null),
            _item(l10n.legalTerms12List1Item4, null),
            _item(l10n.legalTerms12List1Item5, null),
            _item(l10n.legalTerms12List1Item6, null),
          ]),
        ],
      ),
      LegalSectionData(
        number: 13,
        label: l10n.legalTerms13Label,
        title: l10n.legalTerms13Title,
        slideTitle: l10n.legalTerms13SlideTitle,
        summary: l10n.legalTerms13Summary,
        doodle: '${_kDoodle}legal_privacy_06.png',
        blocks: [
          LegalParagraph(l10n.legalTerms13Body1),
          LegalParagraph(l10n.legalTerms13Body2),
          LegalParagraph(l10n.legalTerms13Body3),
          LegalSubheading(l10n.legalTerms13Head1),
          LegalList(ordered: false, items: [
            _item(l10n.legalTerms13List1Item1, null),
            _item(l10n.legalTerms13List1Item2, null),
            _item(l10n.legalTerms13List1Item3, null),
            _item(l10n.legalTerms13List1Item4, null),
          ]),
        ],
      ),
    ],
  );
}
