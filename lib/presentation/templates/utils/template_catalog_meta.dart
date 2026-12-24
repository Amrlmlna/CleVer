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

String templateShortMeta(CVTemplate template, {required bool isIndonesian}) {
  final id = template.id.trim().toLowerCase();
  if (isIndonesian) {
    final mapped = _shortMetaId[id];
    if (mapped != null) return mapped;
    final tag = template.tags.isNotEmpty
        ? template.tags.first.toLowerCase()
        : 'format cv';
    return template.supportsPhoto ? '$tag · pas foto' : '$tag · 1 kolom';
  }
  final mapped = _shortMetaEn[id];
  if (mapped != null) return mapped;
  final tag = template.tags.isNotEmpty
      ? template.tags.first.toLowerCase()
      : 'cv format';
  return template.supportsPhoto ? '$tag · photo' : '$tag · 1-col';
}

String templateFormatSpec(CVTemplate template, {required bool isIndonesian}) {
  final tagsLower = {for (final tag in template.tags) tag.trim().toLowerCase()};
  final id = template.id.trim().toLowerCase();
  final isTwoCol = {'teal', 'europass', 'hospitality'}.contains(id);
  final isAtsFriendly = !isTwoCol && (tagsLower.contains('ats') || id == 'ats');

  if (isIndonesian) {
    final layoutPart = isAtsFriendly
        ? 'ramah ATS'
        : isTwoCol
        ? '2 kolom'
        : '1 kolom rapi';
    final photoPart = template.supportsPhoto ? 'pas foto 3×4' : 'tanpa foto';
    return '1 halaman A4 · $layoutPart · $photoPart';
  }
  final layoutPart = isAtsFriendly
      ? 'ATS-friendly'
      : isTwoCol
      ? '2-column'
      : 'single-column';
  final photoPart = template.supportsPhoto ? '3×4 photo' : 'no photo';
  return '1-page A4 · $layoutPart · $photoPart';
}

String templateLocalizedDescription(
  CVTemplate template, {
  required bool isIndonesian,
}) {
  if (!isIndonesian) return template.description;
  return _descriptionsId[template.id.trim().toLowerCase()] ??
      template.description;
}

const Map<String, String> _shortMetaId = {
  'ats': 'standar ats · global',
  'teal': 'modern · pas foto',
  'bumn': 'bumn · pas foto',
  'big4': 'akuntansi · 1 kolom',
  'wall_street': 'keuangan · 1 kolom',
  'stanford': 'kampus · standar ats',
  'banking_odp': 'perbankan · pas foto',
  'swe_tech': 'teknologi · 1 halaman',
  'data_analyst': 'data · analitik',
  'mbb_consulting': 'konsultan · ats',
  'wharton': 'mba · keuangan',
  'mit': 'teknik · kampus',
  'lbs': 'mba · internasional',
  'oxbridge': 'akademik · global',
  'europass': 'eropa · pas foto',
  'lebenslauf': 'jerman · pas foto',
  'lpdp': 'beasiswa · akademik',
  'biodata_id': 'nasional · pas foto',
  'offshore': 'migas · sertifikasi',
  'healthcare': 'nakes · pas foto',
  'educator': 'pengajar · pas foto',
  'hospitality': 'hotel · pas foto',
  'sales_growth': 'sales · kpi',
  'legal': 'hukum · formal',
  'executive': 'pimpinan · formal',
  'corporate': 'korporat · pas foto',
  'minimalist': 'ringkas · modern',
  'academic': 'fresh grad · riset',
  'warm': 'editorial · hangat',
  'compact': 'padat · 1 halaman',
  'timeline': 'linimasa · modern',
};

const Map<String, String> _shortMetaEn = {
  'ats': 'ats standard · global',
  'teal': 'modern · photo',
  'bumn': 'bumn · photo',
  'big4': 'audit · 1-column',
  'wall_street': 'finance · 1-column',
  'stanford': 'university · ats',
  'banking_odp': 'banking · photo',
  'swe_tech': 'tech · 1-page',
  'data_analyst': 'data · analytics',
  'mbb_consulting': 'consulting · ats',
  'wharton': 'mba · finance',
  'mit': 'engineering · campus',
  'lbs': 'mba · international',
  'oxbridge': 'academic · global',
  'europass': 'europe · photo',
  'lebenslauf': 'german · photo',
  'lpdp': 'scholarship · academic',
  'biodata_id': 'indonesia · photo',
  'offshore': 'offshore · tickets',
  'healthcare': 'clinical · photo',
  'educator': 'teaching · photo',
  'hospitality': 'cruise · photo',
  'sales_growth': 'sales · kpi',
  'legal': 'legal · formal',
  'executive': 'leadership · formal',
  'corporate': 'enterprise · photo',
  'minimalist': 'clean · modern',
  'academic': 'fresh grad · research',
  'warm': 'editorial · warm',
  'compact': 'dense · 1-page',
  'timeline': 'timeline · modern',
};

const Map<String, String> _descriptionsId = {
  'ats':
      'Mengikuti pedoman Harvard OCS. Tipografi klasik yang mudah dibaca perekrut global maupun sistem ATS.',
  'teal':
      'Tata letak dua kolom khas dengan sidebar gelap elegan dan opsi pas foto untuk tampil profesional.',
  'bumn':
      'Format satu kolom formal sesuai standar BUMN. Pendidikan, IPK, dan pengalaman tersusun rapi agar mudah dipindai HRD.',
  'big4':
      'Struktur tegas bernuansa charcoal-slate untuk peran audit, pajak, akuntansi, dan advisory.',
  'wall_street':
      'Format klasik padat hitam-putih bergaya investment banking untuk menonjolkan transaksi dan angka.',
  'stanford':
      'Header serif asimetris dengan fokus pengalaman di atas, terinspirasi standar Stanford GSB.',
  'banking_odp':
      'Format navy dan emas berwibawa khusus program ODP, MT perbankan, dan korporat nasional.',
  'swe_tech':
      'Tata letak ringkas mengutamakan tech stack, proyek, dan dampak teknis yang mudah dipindai.',
  'data_analyst':
      'Desain indigo-slate bersih dengan pemetaan alat analitik dan keahlian data yang terstruktur.',
  'mbb_consulting':
      'Format monokrom super tajam bergaya konsultan manajemen dengan sorotan hasil terukur.',
  'wharton':
      'Satu halaman serif klasik rata tengah, cocok untuk pelamar MBA, strategi, dan keuangan.',
  'mit':
      'CV sans-serif teknis yang menonjolkan pendidikan, riset, dan kemampuan rekayasa.',
  'lbs':
      'Tata letak MBA Eropa dengan kolom tanggal di kiri dan hierarki perusahaan yang tegas.',
  'oxbridge':
      'CV serif akademik bergaya Inggris yang menempatkan kredensial di atas riwayat karier.',
  'europass':
      'Standar Eropa dua kolom dengan sidebar sejuk, aksen biru kobalt, dan opsi pas foto.',
  'lebenslauf':
      'CV tabular terinspirasi DIN 5008 Jerman dengan garis seksi bersih dan opsi foto formal.',
  'lpdp':
      'Format serif ilmiah yang menonjolkan pendidikan, IPK, prestasi, dan kepemimpinan untuk beasiswa.',
  'biodata_id':
      'Daftar riwayat hidup formal Indonesia dengan bingkai ganda, tabel biodata, pas foto, dan tanda tangan.',
  'offshore':
      'Format maritim dan migas dengan tabel sertifikat keselamatan serta tiket kompetensi di bagian atas.',
  'healthcare':
      'Tata letak klinis bernuansa petrol yang menonjolkan STR/SIP, lisensi medis, dan opsi foto formal.',
  'educator':
      'CV serif bernuansa burgundy-slate hangat untuk guru, dosen, dan pengajar dengan opsi pas foto.',
  'hospitality':
      'Desain dua kolom sand-slate untuk industri perhotelan, F&B, layanan, dan kapal pesiar.',
  'sales_growth':
      'Resume komersial beraksen emerald dengan kotak ringkasan KPI untuk menonjolkan capaian target.',
  'legal':
      'CV serif bermargin lapang dan berwibawa untuk firma hukum, legal counsel, dan kepatuhan.',
  'executive':
      'Tipografi serif halus dengan kolom tanggal bergaya konsultan untuk posisi pimpinan dan manajerial.',
  'corporate':
      'Header slate-navy rapi untuk kebutuhan korporat, perbankan, dan instansi dengan opsi foto.',
  'minimalist':
      'Sans-serif modern bergaya Swiss dengan ruang napas lega dan hierarki informasi yang bersih.',
  'academic':
      'Format serif bergaya LaTeX yang mengutamakan pendidikan, ideal untuk fresh graduate dan riset.',
  'warm':
      'Nuansa kertas ivory hangat dipadukan aksen terracotta lembut untuk kesan ramah dan editorial.',
  'compact':
      'Tata letak padat satu halaman yang dirancang khusus untuk pengalaman karier panjang.',
  'timeline':
      'Aksen garis linimasa vertikal tipis untuk menampilkan progres karier secara runtut dan modern.',
};
