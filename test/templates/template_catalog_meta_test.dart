import 'package:clever/core/utils/template_display_name.dart';
import 'package:clever/domain/entities/cv_template.dart';
import 'package:clever/l10n/generated/app_localizations_en.dart';
import 'package:clever/l10n/generated/app_localizations_id.dart';
import 'package:clever/presentation/templates/utils/template_catalog_meta.dart';
import 'package:flutter_test/flutter_test.dart';

const _allIds = <String>[
  'ats',
  'teal',
  'bumn',
  'big4',
  'wall_street',
  'stanford',
  'banking_odp',
  'swe_tech',
  'data_analyst',
  'mbb_consulting',
  'wharton',
  'mit',
  'lbs',
  'oxbridge',
  'europass',
  'lebenslauf',
  'lpdp',
  'biodata_id',
  'offshore',
  'healthcare',
  'educator',
  'hospitality',
  'sales_growth',
  'legal',
  'executive',
  'corporate',
  'minimalist',
  'academic',
  'warm',
  'compact',
  'timeline',
];

List<CVTemplate> _catalog() => [
  for (final id in _allIds)
    CVTemplate(
      id: id,
      name: id,
      description: 'Fallback desc for $id',
      thumbnailUrl: '',
      tags: id == 'ats' ? const ['ATS', 'Simple'] : const ['Corporate'],
      supportsPhoto: const {
        'teal',
        'bumn',
        'banking_odp',
        'europass',
        'lebenslauf',
        'biodata_id',
        'healthcare',
        'educator',
        'hospitality',
        'corporate',
      }.contains(id),
    ),
];

void main() {
  final l10nId = AppLocalizationsId();
  final l10nEn = AppLocalizationsEn();

  test('ATS Harvard is always #1 in spotlight and popular filter', () {
    final reversed = _catalog().reversed.toList();

    final spotlight = spotlightTemplates(reversed);
    expect(spotlight.first.id, 'ats');
    expect(spotlight.length, 4);

    final popular = filterTemplates(reversed, TemplateCategory.popular);
    expect(popular.first.id, 'ats');
    expect(popular.map((t) => t.id), popularTemplateIds);
  });

  test('every template ID resolves localized ARB name, meta, spec, and desc in ID and EN', () {
    for (final template in _catalog()) {
      for (final l10n in [l10nId, l10nEn]) {
        expect(
          templateDisplayName(template.id, l10n),
          isNot(template.id),
          reason: 'Missing ARB display name for ${template.id} (${l10n.localeName})',
        );
        expect(templateShortMeta(template, l10n), isNotEmpty);
        expect(templateFormatSpec(template, l10n), isNotEmpty);
        expect(
          templateLocalizedDescription(template, l10n),
          isNot(template.description),
          reason: 'Missing ARB description for ${template.id} (${l10n.localeName})',
        );
      }
    }
  });

  test('English locale uses internationalized names without Indonesian leaks', () {
    expect(templateDisplayName('biodata_id', l10nEn), 'Formal Biodata');
    expect(templateDisplayName('biodata_id', l10nId), 'Daftar Riwayat Hidup');
    expect(templateDisplayName('lpdp', l10nEn), 'LPDP Scholarship');
    expect(templateDisplayName('offshore', l10nEn), 'Offshore & Oil/Gas');
    expect(templateDisplayName('healthcare', l10nEn), 'Healthcare & Clinical');
    expect(templateDisplayName('educator', l10nEn), 'Teacher & Educator');
    expect(templateDisplayName('hospitality', l10nEn), 'Hospitality & Cruise');
    expect(templateDisplayName('big4', l10nId), 'Big 4 Audit & Pajak');
    expect(templateDisplayName('big4', l10nEn), 'Big 4 Audit & Tax');
  });

  test('category filters include expected flagship templates', () {
    final templates = _catalog();
    expect(
      filterTemplates(templates, TemplateCategory.bumnBank).map((t) => t.id),
      containsAll(['bumn', 'banking_odp', 'big4', 'biodata_id']),
    );
    expect(
      filterTemplates(templates, TemplateCategory.campus).map((t) => t.id),
      containsAll(['ats', 'stanford', 'lpdp', 'wharton']),
    );
    expect(
      filterTemplates(templates, TemplateCategory.global).map((t) => t.id),
      containsAll(['ats', 'europass', 'lebenslauf', 'mbb_consulting']),
    );
    expect(
      filterTemplates(templates, TemplateCategory.roles).map((t) => t.id),
      containsAll(['swe_tech', 'data_analyst', 'offshore', 'legal']),
    );
  });

  test('unknown template ID falls back gracefully in both locales', () {
    const unknown = CVTemplate(
      id: 'future_custom',
      name: 'Future Custom',
      description: 'Fallback description',
      thumbnailUrl: '',
      tags: ['Modern'],
      supportsPhoto: true,
    );

    expect(templateDisplayName(unknown.id, l10nEn), 'future_custom');
    expect(
      templateLocalizedDescription(unknown, l10nId),
      'Fallback description',
    );
    expect(
      templateLocalizedDescription(unknown, l10nEn),
      'Fallback description',
    );
    expect(templateShortMeta(unknown, l10nId), 'modern · pas foto');
    expect(templateShortMeta(unknown, l10nEn), 'modern · photo');
    expect(templateFormatSpec(unknown, l10nId), contains('pas foto 3×4'));
    expect(templateFormatSpec(unknown, l10nEn), contains('3×4 photo'));
    expect(spotlightTemplates([unknown]).single.id, 'future_custom');
  });
}
