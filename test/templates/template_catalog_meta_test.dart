import 'package:clever/domain/entities/cv_template.dart';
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
      description: 'English desc for $id',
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
  test('ATS Harvard is always #1 in spotlight and popular filter', () {
    final reversed = _catalog().reversed.toList();

    final spotlight = spotlightTemplates(reversed);
    expect(spotlight.first.id, 'ats');
    expect(spotlight.length, 4);

    final popular = filterTemplates(reversed, TemplateCategory.popular);
    expect(popular.first.id, 'ats');
    expect(popular.map((t) => t.id), popularTemplateIds);
  });

  test('every known template ID has Indonesian description and short meta', () {
    for (final template in _catalog()) {
      final descId = templateLocalizedDescription(template, isIndonesian: true);
      expect(
        descId,
        isNot(template.description),
        reason: 'Missing Indonesian description for ${template.id}',
      );
      expect(templateShortMeta(template, isIndonesian: true), isNotEmpty);
      expect(templateShortMeta(template, isIndonesian: false), isNotEmpty);
      expect(templateFormatSpec(template, isIndonesian: true), isNotEmpty);
    }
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

  test('unknown template ID falls back gracefully', () {
    const unknown = CVTemplate(
      id: 'future_custom',
      name: 'Future Custom',
      description: 'Fallback description',
      thumbnailUrl: '',
      tags: ['Modern'],
      supportsPhoto: true,
    );

    expect(
      templateLocalizedDescription(unknown, isIndonesian: true),
      'Fallback description',
    );
    expect(
      templateShortMeta(unknown, isIndonesian: true),
      'modern · pas foto',
    );
    expect(
      templateFormatSpec(unknown, isIndonesian: true),
      contains('pas foto 3×4'),
    );
    expect(spotlightTemplates([unknown]).single.id, 'future_custom');
  });
}
