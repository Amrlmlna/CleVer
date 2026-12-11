# Onboarding Redesign — Analytics Cutover Memo

Android build 59 is the redesign baseline. The activation and ads dashboard
starts with the release that sends analytics schema 2.

## Historical redesign definitions

| Event | Before | After |
|---|---|---|
| `onboarding_welcome_step_viewed` | phase `welcome`, steps 0–5 (legacy 6-step questionnaire) | Build 59 recorded questionnaire indexes 0–6. It did not reliably record the initial view or the Career Bank intro. |
| `onboarding_data_input_step_viewed` | phase `data_input`, steps 0–6 (7-page panel) | phase `data_input`, steps 0–6 (same panel steps, new UI; step 0 now fires on panel-sheet open instead of route mount) |
| `onboarding_completed` | fired at panel submit | unchanged, same trigger |
| `auth_guard_viewed` / `auth_guard_interaction` (feature `momentum_forced_auth`) | fired post-onboarding for unauthenticated users | **retired** — post-panel users are always authenticated; the forced wall branch was removed |
| `identify` timing | end of onboarding (panel submit → sign-in) | top of the funnel (GetStarted auth step); historical anonymous→identified stitching changes shape |
| `onboarding_discovery_selected` | defined, never fired | The redesign initially removed the question. Schema 2 adds optional discovery and emits `growth_discovery_resolved`. |

## Android delivery fix

posthog_flutter was lockfile-pinned at 5.11.1 whose Android dependency
range resolved to native SDKs incompatible with the plugin's
`PostHogAndroidConfig` calls (`NoSuchMethodError` at init). Older Android
builds affected by that failure have incomplete tracking. The current lockfile
uses 5.58.4, and the connected project has Android data from builds before 59.

## Dashboards

- Keep the pre-redesign definitions and the Android build 59 baseline
  available for historical comparisons. Use schema 2 for the release funnel.
- Use the explicitly captured sign-up and authentication events as the
  entry steps. The retired navigator observer never supplied the new funnel.

## Activation and ads instrumentation

The new dashboard uses release-mode Android events with the `growth_` prefix
and `analytics_schema: 2`. Its launch window starts when the instrumented app
ships. Keep the existing dashboards for earlier builds.

- Activation starts at `growth_signup_started`. Authentication records the
  method and whether Firebase created the account. The funnel uses new accounts
  and a seven-day window to a successful local PDF save.
- The separate 14-day total funnel starts at sign-up and ends at an optional
  in-app answer about the first PDF. It includes every welcome screen, common
  Career Bank checkpoints, job input, CV data review, template selection and
  preview, and the saved PDF. Manual entry and CV import have their own funnels.
- Native review requests are tracked independently. Feedback is an optional
  Helpful, Not yet, or Skip card on Home. The first-export offer is reserved
  once per account on the current installation.
- Discovery records one submitted source or a skip after the agreement. This
  is self-reported discovery. Track tagged install attribution independently.
- An export attempt ID connects export milestones to ad outcomes. A paid
  export or cached PDF reopen is a bypass. An eligible request that ends
  without a show or impression is a no-show. Report unresolved attempts
  separately. A shown ad can be dismissed without an observed reward callback.
  An SDK reward callback does not grant an additional export.

## Retired captures in schema 2

| Older event | Current source |
| --- | --- |
| `onboarding_welcome_step_viewed` | `growth_welcome_step_viewed` with a stable step name |
| `onboarding_data_input_step_viewed` | `growth_onboarding_panel_step_viewed` and `growth_onboarding_panel_opened` |
| `onboarding_completed` | `growth_onboarding_completed` |
| `momentum_step_viewed` | Named job input, CV review, template list, and preview milestones |
| `cv_export_started` | `growth_export_requested` and `growth_export_generation_started` |
| `cv_export_succeeded` | `growth_pdf_saved` |
| `cv_generation_failed` | Separate `growth_export_blocked` and `growth_export_failed` events |
| `review_prompt_requested` | `growth_native_review_requested` |
| `paywall_interaction` purchase success | `subscription_purchased` for a reported checkout purchase and `paywall_already_active` for an existing entitlement |
| `analytics_debug_ping` | Removed |

Native application lifecycle tracking remains enabled. Checkout diagnostics
send reason codes instead of store exception messages. Keep CV contents,
contact details, and raw error strings out of event properties.

Before rollout, confirm that the release build sends the schema 2 sign-up,
Career Bank, PDF, and feedback events to the connected Android project.
Verify native ad callbacks with a test configuration. iOS and web use a
different configured PostHog token and require independent destination checks.
