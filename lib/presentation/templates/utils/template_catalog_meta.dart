import 'package:clever/l10n/generated/app_localizations.dart';

import '../../../domain/entities/cv_template.dart';

enum TemplateCategory { all, popular, bumnBank, campus, global, roles }

// ponytail: curated order over backend flagship list with ATS Harvard #1;
// swap to server popularity scores when real selection telemetry exists.
const List<String> popularTemplateIds = <String>[
  'ats',
  'bumn',
  'teal',
  'banking_odp',
  'wall_street',
  'big4',
  'stanford',
  'swe_tech',
];

const Set<String> _bumnBankIds = {
  'bumn',
  'banking_odp',
  'big4',
  'biodata_id',
  'corporate',
  'wall_street',
  'executive',
  'mbb_consulting',
};

const Set<String> _bumnBankTags = {
  'bumn',
  'banking',
  'finance',
  'corporate',
  'indonesia',
  'consulting',
};

const Set<String> _campusIds = {
  'ats',
  'stanford',
  'wharton',
  'mit',
  'lbs',
  'oxbridge',
  'lpdp',
  'academic',
};

const Set<String> _campusTags = {
  'university',
  'mba',
  'academic',
  'scholarship',
  'fresh grad',
};

const Set<String> _globalIds = {
  'ats',
  'wall_street',
  'mbb_consulting',
  'europass',
  'lebenslauf',
  'lbs',
  'oxbridge',
  'stanford',
  'wharton',
  'mit',
  'minimalist',
};

const Set<String> _globalTags = {'international', 'ats', 'global'};

const Set<String> _rolesIds = {
  'swe_tech',
  'data_analyst',
  'offshore',
  'healthcare',
  'educator',
  'hospitality',
  'sales_growth',
  'legal',
  'teal',
  'warm',
  'compact',
  'timeline',
};

const Set<String> _rolesTags = {
  'tech',
  'data',
  'engineering',
  'healthcare',
  'education',
  'hospitality',
  'sales',
  'marketing',
  'legal',
  'modern',
  'editorial',
};

List<CVTemplate> spotlightTemplates(List<CVTemplate> templates) {
  final ranked = _rankByPopular(templates);
  final source = ranked.isNotEmpty ? ranked : templates;
  return source.take(4).toList(growable: false);
}

List<CVTemplate> filterTemplates(
  List<CVTemplate> templates,
  TemplateCategory category,
) {
  return switch (category) {
    TemplateCategory.all => templates,
    TemplateCategory.popular => (() {
      final ranked = _rankByPopular(templates);
      return ranked.isNotEmpty ? ranked : templates;
    })(),
    TemplateCategory.bumnBank =>
      templates
          .where((t) => _matches(t, _bumnBankIds, _bumnBankTags))
          .toList(growable: false),
    TemplateCategory.campus =>
      templates
          .where((t) => _matches(t, _campusIds, _campusTags))
          .toList(growable: false),
    TemplateCategory.global =>
      templates
          .where((t) => _matches(t, _globalIds, _globalTags))
          .toList(growable: false),
    TemplateCategory.roles =>
      templates
          .where((t) => _matches(t, _rolesIds, _rolesTags))
          .toList(growable: false),
  };
}

List<CVTemplate> _rankByPopular(List<CVTemplate> templates) {
  final byId = {for (final t in templates) t.id.trim().toLowerCase(): t};
  return [
    for (final id in popularTemplateIds)
      if (byId[id] case final template?) template,
  ];
}

bool _matches(CVTemplate template, Set<String> ids, Set<String> tags) {
  if (ids.contains(template.id.trim().toLowerCase())) return true;
  return template.tags.any((tag) => tags.contains(tag.trim().toLowerCase()));
}

String templateShortMeta(CVTemplate template, AppLocalizations l10n) {
  return switch (template.id.trim().toLowerCase()) {
    'ats' => l10n.templateMetaAts,
    'teal' => l10n.templateMetaTeal,
    'bumn' => l10n.templateMetaBumn,
    'big4' => l10n.templateMetaBig4,
    'wall_street' => l10n.templateMetaWallStreet,
    'stanford' => l10n.templateMetaStanford,
    'banking_odp' => l10n.templateMetaBankingOdp,
    'swe_tech' => l10n.templateMetaSweTech,
    'data_analyst' => l10n.templateMetaDataAnalyst,
    'mbb_consulting' => l10n.templateMetaMbbConsulting,
    'wharton' => l10n.templateMetaWharton,
    'mit' => l10n.templateMetaMit,
    'lbs' => l10n.templateMetaLbs,
    'oxbridge' => l10n.templateMetaOxbridge,
    'europass' => l10n.templateMetaEuropass,
    'lebenslauf' => l10n.templateMetaLebenslauf,
    'lpdp' => l10n.templateMetaLpdp,
    'biodata_id' => l10n.templateMetaBiodataId,
    'offshore' => l10n.templateMetaOffshore,
    'healthcare' => l10n.templateMetaHealthcare,
    'educator' => l10n.templateMetaEducator,
    'hospitality' => l10n.templateMetaHospitality,
    'sales_growth' => l10n.templateMetaSalesGrowth,
    'legal' => l10n.templateMetaLegal,
    'executive' => l10n.templateMetaExecutive,
    'corporate' => l10n.templateMetaCorporate,
    'minimalist' => l10n.templateMetaMinimalist,
    'academic' => l10n.templateMetaAcademic,
    'warm' => l10n.templateMetaWarm,
    'compact' => l10n.templateMetaCompact,
    'timeline' => l10n.templateMetaTimeline,
    _ => (() {
      final tag = template.tags.isNotEmpty
          ? template.tags.first.toLowerCase()
          : l10n.templateMetaDefaultTag;
      return template.supportsPhoto
          ? l10n.templateMetaFallbackPhoto(tag)
          : l10n.templateMetaFallbackSingle(tag);
    })(),
  };
}

String templateFormatSpec(CVTemplate template, AppLocalizations l10n) {
  final tagsLower = {for (final tag in template.tags) tag.trim().toLowerCase()};
  final id = template.id.trim().toLowerCase();
  final isTwoCol = {'teal', 'europass', 'hospitality'}.contains(id);
  final isAtsFriendly = !isTwoCol && (tagsLower.contains('ats') || id == 'ats');

  final layoutPart = isAtsFriendly
      ? l10n.templateSpecAts
      : isTwoCol
      ? l10n.templateSpecTwoCol
      : l10n.templateSpecSingleCol;
  final photoPart = template.supportsPhoto
      ? l10n.templateSpecWithPhoto
      : l10n.templateSpecNoPhoto;
  return '${l10n.templateSpecOnePage} · $layoutPart · $photoPart';
}

String templateLocalizedDescription(
  CVTemplate template,
  AppLocalizations l10n,
) {
  return switch (template.id.trim().toLowerCase()) {
    'ats' => l10n.templateDescAts,
    'teal' => l10n.templateDescTeal,
    'bumn' => l10n.templateDescBumn,
    'big4' => l10n.templateDescBig4,
    'wall_street' => l10n.templateDescWallStreet,
    'stanford' => l10n.templateDescStanford,
    'banking_odp' => l10n.templateDescBankingOdp,
    'swe_tech' => l10n.templateDescSweTech,
    'data_analyst' => l10n.templateDescDataAnalyst,
    'mbb_consulting' => l10n.templateDescMbbConsulting,
    'wharton' => l10n.templateDescWharton,
    'mit' => l10n.templateDescMit,
    'lbs' => l10n.templateDescLbs,
    'oxbridge' => l10n.templateDescOxbridge,
    'europass' => l10n.templateDescEuropass,
    'lebenslauf' => l10n.templateDescLebenslauf,
    'lpdp' => l10n.templateDescLpdp,
    'biodata_id' => l10n.templateDescBiodataId,
    'offshore' => l10n.templateDescOffshore,
    'healthcare' => l10n.templateDescHealthcare,
    'educator' => l10n.templateDescEducator,
    'hospitality' => l10n.templateDescHospitality,
    'sales_growth' => l10n.templateDescSalesGrowth,
    'legal' => l10n.templateDescLegal,
    'executive' => l10n.templateDescExecutive,
    'corporate' => l10n.templateDescCorporate,
    'minimalist' => l10n.templateDescMinimalist,
    'academic' => l10n.templateDescAcademic,
    'warm' => l10n.templateDescWarm,
    'compact' => l10n.templateDescCompact,
    'timeline' => l10n.templateDescTimeline,
    _ => template.description,
  };
}
