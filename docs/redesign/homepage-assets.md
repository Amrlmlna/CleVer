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

Not exported (runtime-generated, not assets): Recent-PDF card previews (pdfx thumbnail
or a placeholder), the hero AnimatedFace (reuses the existing
`assets/Lottie/SignInFormAuthLoadingAnimatedFace.json` already used by `CleverMascot`).
