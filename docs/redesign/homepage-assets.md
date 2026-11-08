# Homepage redesign — asset provenance

All assets below were exported from the Figma staging page ("Staging - Final Page",
section `HomePageNewDesign` 752:1764) via the Figwright MCP. Raster illustrations are
the original embedded image bytes (`save_image_fills`); icons/textures are node renders
(`save_screenshots`, PNG @3x, SVG kept in `.figwright-assets/` as reference).

| Asset file (assets/images/home/) | Figma node | Source frame | Notes |
|---|---|---|---|
| `empty_recent_pdfs.png` | 701:1134 (image fill) | HomePageScreenEmptyState 668:794 | Original 1230×1278 PNG |
| `empty_notifications.png` | 738:1200 (image fill) | NotificationPageEmptyState 729:1064 | Original 1230×1278 PNG |
| `brush_create_cv.png` | 704:1226 (`path56-7`, g48 mask) | HomePageScreen 704:1161 | Brush texture, full-opacity `leaf`; render at 10% opacity in code (group opacity lives on the parent in Figma) |
| `brush_import_main.png` | 704:1236 (`path8-1`) | HomePageScreen 704:1161 | Same 10% opacity rule |
| `brush_import_tail.png` | 704:1237 (`path5-5`) | HomePageScreen 704:1161 | Same 10% opacity rule |
| `ic_bell.png` | 704:1260 (`notifications` instance) | HomePageScreen 704:1161 | Vanilla `#EEEBDA` glyph @3x |
| `ic_nav_home_active.png` | 704:1167 (`Home` instance) | HomePageScreen 704:1161 | Vanilla glyph, active nav @3x |
| `ic_nav_draft.png` | 704:1170 (`Files / File Document`) | HomePageScreen 704:1161 | Midnight `#282B4A` glyph @3x |
| `ic_nav_career_bank.png` | 704:1172 (`General / Category`) | HomePageScreen 704:1161 | Midnight glyph @3x |
| `ic_add_pill.png` | 704:1229 (`add` instance) | HomePageScreen 704:1161 | Vanilla plus glyph for the buat-cv pill @3x |
| `avatar_fallback.png` | 704:1261 (`User 03C` instance) | HomePageScreen 704:1161 | Illustrated avatar fallback @3x; replaced by the user's `photoUrl` when present |
| `ic_bell_ringing.png` / `ic_bell_plain.png` | 742:1283 / 742:1263 | NotificationPage 738:1215 | Unread/read notification card bells @3x |
| `header_doodle_blob.png` / `header_doodle_sketch.png` | 738:1230 / 738:1232 | NotificationPage 738:1215 | Page-header band doodles @3x, rendered at 35% / 27% opacity in `CleverPageHeader` |
| `ic_add_fab.png` | 704:1174 (`add` instance) | HomePageScreen 704:1161 | Midnight plus for the FAB @3x |
| `ic_close.png` | 744:1524 (`X` instance) | QuickAddNewOpenState 744:1305 | Midnight close glyph @3x |
| `ic_section_experience.png` / `ic_section_education.png` / `ic_section_certification.png` / `ic_section_skills.png` | 746:1741 / 746:1681 / 746:1665 / 746:1673 | QuickAddNewOpenState 744:1305 | FAB menu section icons @3x |
| `ic_edit_pencil.png` / `ic_diamond.png` / `ic_crown.png` / `ic_password.png` / `ic_globe.png` / `ic_data.png` / `ic_refresh.png` / `ic_help.png` / `ic_help_filled.png` / `ic_file_shield.png` / `ic_logout.png` / `ic_trash.png` | 720:1901 / 718:1828 / 729:1056 / 727:873 / 727:897 / 727:900 / 727:907 / 727:935 / 727:938 / 727:950 / 727:999 / 727:1002 | ProfilePage 714:1383 | Profile-page row icons @3x; tinted per row via `TintedAssetIcon` |
| `ic_arrow_down_right.png` | 704:1240 (`Arrow down-right` instance) | HomePageScreen 704:1161 | Row/pill arrow @3x |

Not exported (runtime-generated, not assets): Recent-PDF card previews (pdfx thumbnail
or a placeholder), the hero AnimatedFace (reuses the existing
`assets/Lottie/SignInFormAuthLoadingAnimatedFace.json` already used by `CleverMascot`).
