# Design System Migration & Deferred Removals

The Clever design system (`lib/core/theme/clever/`) is the new foundation built
from the onboarding redesign (Figma "Clever CV UI" › Staging - Final Page). The
legacy design system is **frozen**: it stays functional for everything outside
onboarding until the app-wide reface, then gets removed entirely.

## Rules

1. No new usages of legacy tokens/styles in redesign work.
2. No new tokens added to legacy files.
3. No early deletion — every item below is removed only when its last consumer
   is migrated (or at the app-wide reface).

## Legacy surfaces (frozen, header-flagged)

| Surface | File | Removal condition |
|---|---|---|
| `AppColors` | `lib/core/theme/app_colors.dart` | Last non-onboarding consumer migrated to `CleverColors` |
| `AppTextStyles` | `lib/core/theme/app_text_styles.dart` | Last non-onboarding consumer migrated to `CleverTypography` |
| `AppTheme` | `lib/core/theme/app_theme.dart` | `lightTheme`/`sheetTheme` consumers migrated; `darkTheme` is already unused (ThemeMode forced light in `main.dart`) |

## Deferred removal checklist (Flutter)

- [ ] `AppTheme.darkTheme` + its wiring in `main.dart` (unused today; safe batch with reface cleanup)
- [x] Old welcome questionnaire widgets (`onboarding_welcome_page.dart` steps: wall-of-pain, selection list, time scroll, comparison, final reveal, carousel screen, tweet cards, `OnboardingSelectionCard`, `onboarding_morph_painter.dart`) — deleted 2026-10-31 (B3); `/onboarding` now serves `CleverGetStartedPage`
- [x] `/onboarding/form` standalone route — removed with the redesign; the form lives inside the intro panel sheet
- [ ] `onboardingAuthCaptureProvider` + `DashboardNavigationHandler.handleOnboardingSuccess` forced auth-wall path — the forced wall is gone (Phase G/ad244b1); the flag now only carries the panel→create-job navigation signal, so the remaining cleanup is a rename/removal during the reface
- [x] `onboarding_discovery_selected` analytics event — removed with the redesign (not defined or fired anywhere)
- [ ] `AppColors`, `AppTextStyles`, `AppTheme` — final deletion after app-wide reface

## Deferred removal checklist (backend, `backend-express`)

- [x] The five AI routes (`/cv/rewrite`, `/cv/parse`, `/cv/parse-entity`, `/education/parse-study-card`, `/job/extract`) now REQUIRE auth like every other endpoint — owner decision 2026-11-05 (no env gate, no anonymous tier; `aiLimiterAnonymous` + the dynamic limiter switch deleted). backend-express `staging` commits `34ab6db` + `e467bf3` (final gate removal). Deploy note: pre-auth-first app versions still in production lose these endpoints until they update; the Flutter guard now also requires auth for `/onboarding/intro`, where the panel calls these routes.
- [x] Identity-free AI cache binding — all AI cache keys + the `/cv/generate` PDF cache key are uid-scoped (`scopedKey` helper)
- [x] `templateId` path-traversal allowlist on `/cv/generate` (templateMetadata check + PDFService path-containment guard)
- [x] `maxOutputTokens` cap (2048) on the JSON generation path
- [x] Sealed-library reads fixed — `/cv/drafts` sorts after decryption (a sealed draft has no `createdAt` field, so Firestore `orderBy` would drop every sealed draft); completed-CV writes replace the whole record so legacy plaintext fields cannot survive beside `{_enc,...}`

## Migration status

| Phase | Scope | Status |
|---|---|---|
| A1 | Token layer (`CleverPalette`, `CleverColors`, `CleverTypography`, `CleverDimensions`, `CleverMotion`) | Done |
| A2 | Shared Clever components (`clever_button`, `clever_google_button`, `clever_text_field`, `clever_nav_action_bar`, `clever_progress_bar`, `clever_option_tile`, `clever_sheet`, `clever_divider` + widget tests) | Done |
| B | GetStarted / SignUp / SignIn / Welcome steps 1–7 / legal scaffold | Done (device-confirmed; commits 9ec810e…ad244b1) |
| C | Input panel restyle (header, method choice, lists, forms, dictate, skills, complete) | Done (device-confirmed; 8fd4bd8 retired all legacy panel files) |
| C2 | Input panel recolour — orange → midnight, matching the Figma design of record | Done (see "Input panel colour pattern" below) |
| D | Loading screens + mascot | Mostly done — getStarted/signUp/signIn/authLoading/step7 mascot live; Import/KHS mascot variants + auth face offsets pending (needs Figwright session) |
| E | Analytics (PostHog 5.58.4 fix, cutover memo, guard sheets) | Done (80101c6 + ba56160); welcome-step events still missing — see analytics-cutover.md |
| F | Backend security (AI routes auth-required, uid cache binding, templateId, token cap) | Done on backend `staging` (owner decision 2026-11-05) |
| G | Auth guard cleanup (sign-in skip, dead auth wall removed) | Done (ad244b1) |
| Reface | Migrate all non-onboarding UI off legacy tokens, then delete legacy files | In progress (career bank, drafts/PDFs, support + secondary sheets done — see below) |

## Career bank reface (phase R1)

The **career bank** (the profile tab behind the floating nav capsule) was the
last major surface still running on raw Material. Its stacked sections now
open onto pages built from the same components as the onboarding input
panel, so the panel and the career bank read as one product.

| Before (legacy) | After (Clever) |
|---|---|
| `Card` + `ListTile` rows with a trailing trash `IconButton` | `CleverEntryRow` — title over a muted meta line, ↗ on the right, hairline rules between entries |
| `TextButton.icon` "+ tambah" | `CleverAddCircleButton` — the circled "+" from the panel header |
| `AlertDialog` delete confirmation | `CleverConfirmSheet` |
| Material `Chip` skill pills | `CleverSkillChip` (surfaceSelected, r20, thin ✕) |
| `CustomTextFormField` (floating label, theme font) | `CleverTextField` (`outline` surface) |
| Legacy gender toggle (`colorScheme.primary`) | `CleverGenderChips` |
| `Colors.white` page + black Material save bar | `bgCanvas` page + midnight `CleverRadius.field` save pill |
| `TextStyle(fontSize: 26, w900)` import CTA, raw 64px count numeral | `CleverTypography.h2` / `CleverTypography.count` |

New shared components (both surfaces now use them):

- `lib/presentation/common/widgets/clever/clever_entry_list.dart` —
  `CleverEntryRow`, `CleverEntryDivider`, `CleverEntryColumn`,
  `CleverListHeader`, `CleverAddCircleButton` and the
  `CleverEntrySurface` enum (`midnight` for the onboarding panel, `canvas`
  for the cream career-bank pages).
- `lib/presentation/common/widgets/clever/clever_skill_chip.dart` —
  `CleverSkillChip`.

The onboarding panel's list was the reference for this pass: the
`CleverEntryRow` / `CleverEntryList` moved out of
`clever_list_step_widgets.dart` into the shared file, so the panel keeps
its midnight surface and the career bank gets the canvas one from the same
code.

The CV import dialog and its success sheet were refaced in phase R3 below.
Still legacy in the career bank: the location autocomplete's option list.

## Drafts + generated PDFs reface (phase R2)

The drafts tab ("drafts" / "generated" PDFs) was the last tab still
mixing legacy widgets into a Clever page. Both tabs now reuse the same
components as the rest of the app:

| Before (legacy) | After (Clever) |
|---|---|
| Raw `TextField` with an uppercase w900 hint on the generated tab | `CleverTextField` (`raised` surface + search icon) — the same field as the add-skill sheet |
| Generated-tab template filters: r12 uppercase chips with an `outlineVariant` border | `CleverPill` (dense) — the notification page's pill |
| Drafts folder count badge: midnight r20 chip | `CleverPill` — fully rounded, like the notification filters |
| Drafts search field on the `inset` surface | `CleverTextField` (`raised` surface) — the add-skill search bar |
| Generated-tab empty / no-results states in raw `TextStyle` + `colorScheme` | `CleverTypography` + `CleverColors` |
| Completed-CV long-press sheet: `ListTile` on `surfaceContainerHigh` | Clever sheet (canvas, r44) with `_SheetRow` rows, matching the drafts sheet |

New shared component:

- `lib/presentation/common/widgets/clever/clever_pill.dart` — `CleverPill`,
  extracted from the notification page's filter chips and now used by the
  notification filters, the drafts folder count badge and the generated-PDF
  template filters.

## Support + secondary sheets reface (phase R3)

The seven remaining legacy surfaces were the ones reached from outside the
main tabs: the download confirmation, the CV import picker, the job-post
scanner, the template gallery, the help centre, the feedback form and the
remove-account step. They now share the same sheet and page language as the
onboarding panel and the career bank.

| Before (legacy) | After (Clever) |
|---|---|
| `DownloadConfirmationDialog` — Material `AlertDialog` with two buttons | `CleverConfirmSheet` (file deleted) |
| CV import sheet: r32 white sheet, uppercase w900 title, grey rounded rows with a circled icon | Clever sheet (canvas, r44, handle), `h3` title, `CleverSourceRow` rows |
| Job-scan sheet: hand-rolled handle, own paddings and row widgets | Same header + `CleverSourceRow` rows as the CV import and KHS scan sheets |
| Import-success sheet: raw `TextStyle` on `colorScheme.surface`, `FilledButton` | Clever sheet, midnight check circle, `surfaceSelected` summary card, `CleverButton` |
| Feedback success sheet: raw `TextStyle` + `FilledButton` | Clever sheet, `CleverButton` |
| Template gallery: `AppBar` on `colorScheme.surface`, square r0 cards, black/gold premium gradient, uppercase labels | `CleverPageHeader(title: selectTemplate)`, `bgCanvas`, `CleverRadius.card` previews with a midnight selection ring, `CleverTypography` labels |
| Lock overlay: black/gold gradient, uppercase badge | Midnight scrim + `CleverRadius.chip` badge in Clever tokens |
| Help centre: `AppBar`, `Card` list tiles, raw `TextStyle` | `CleverPageHeader`, `surfaceSelected` support cards + FAQ rows, `CleverTypography` |
| Feedback form: `DropdownButton`, `CustomTextFormField`, `ElevatedButton`, raw `TextStyle` | `CleverPill` category row, `CleverTextField` (`raised`), `CleverButton(busy:)` |
| Remove-account step: `colorScheme` cards, uppercase labels, default `SwitchListTile` colours | `surfaceSelected` cards, `CleverTypography`, midnight track / canvas thumb switch |

New shared component:

- `lib/presentation/common/widgets/clever/clever_source_row.dart` —
  `CleverSourceRow`, extracted from the KHS scan sheet and now shared by the
  KHS, job-scan and CV-import sheets.

## Input panel colour pattern (phase C2)

The onboarding **input panel** (Figma section *Onboarding Input Panel Step*) uses
the midnight colour pattern. The Figma file was already midnight; the Flutter
implementation was still painting it orange, so phase C2 closed that gap —
the app now matches the design of record.

| Role | Token | Hex |
|---|---|---|
| Panel sheet | `surfaceInverse` | `#282B4A` |
| Sheet drag handle | `bgCanvas` | `#EEEBDA` |
| Text on the sheet | `textOnDark` / `textOnInverse` | `#F8F3F0` / `#EEEBDA` |
| Field on the sheet | `bgCanvas` (`CleverFieldSurface.onPanel`) | `#EEEBDA` |
| Field on a cream form sheet | `surfaceSelected` (`CleverFieldSurface.inset`) | `#DFE1D7` |
| Inset field / option card | `textSecondary` | `#61637A` |
| Action pill | `surfaceInverse` on cream, `bgCanvas` on midnight | `#282B4A` / `#EEEBDA` |

What changed:

- `CleverNavTone.orange` and `CleverButtonStyle.action` are gone — no orange
  action surface remains in the panel. `CleverFieldSurface.filledOnAction`
  became `CleverFieldSurface.onPanel`.
- The panel sheet, method cards, gender chips, ketik/dikte toggle, dictate
  orb and icons, skill chips, list fade, intro CTA and intro progress bar are
  all midnight-based now.
- `CleverColors.surfaceFieldOnAction` was deleted (unused); `bgAction`,
  `surfaceField` and `textAccent` stay because the **welcome steps**, the
  profile page, the auth and university-picker screens still use them — those
  are outside the input panel and belong to the Reface phase.
- In Figma the same recolour landed on the shared components
  (`Nav/ActionBarOnVanillaSurface` → renamed `Nav/ActionBarOnMidnightSurface`,
  `ToggleMode*` track) and on the ambient glow behind "career bank", which
  went from orange `#EC5E27` to midnight `#282B4A`.

