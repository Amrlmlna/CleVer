import 'package:clever/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../profile/models/profile_section_data.dart';
import '../../profile/pages/section_edit_page.dart';

class PowerPlusNavigationHandler {
  static void openSection(
    BuildContext context,
    StatefulNavigationShell navigationShell,
    SectionType type,
  ) {
    if (type == SectionType.personalInfo) return;

    final l10n = AppLocalizations.of(context)!;
    navigationShell.goBranch(2);
    SectionEditPage.push(
      context,
      ProfileSectionData.forType(type, l10n),
      autoOpenAddSheet: true,
    );
  }
}
