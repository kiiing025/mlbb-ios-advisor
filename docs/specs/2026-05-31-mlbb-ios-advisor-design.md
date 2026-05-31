# MLBB iPhone Advisor Design

## Overview

Build a native iPhone companion app for Mobile Legends: Bang Bang that helps with draft picks, counter-picks, item builds, emblem choices, and mid-game item swaps. The app must stay fair-play: it will not hook into MLBB, read game memory, sniff network traffic, automate gameplay, inject overlays, hide itself, or bypass anti-cheat. Inputs come from quick manual selection, saved comps, optional user-provided screenshots, and public/cached data sources.

## Product Shape

The app should feel like an OP.GG-style MLBB advisor for iPhone, focused on speed during draft and clarity during item decisions.

Primary workflows:

1. Draft Advisor: choose lane, optional own hero, allied heroes, and enemy heroes through quick buttons/search.
2. Recommendation Output: show best hero pick, two alternatives, compact reasons, battle spell, emblem, and a six-item build.
3. Counter Items: choose enemy items or game situation flags, then get prioritized item swaps and threat warnings.
4. Saved Comps: save common enemy compositions such as heavy CC, all physical, burst magic, healer/regen, or late-game marksman core.
5. Screenshot Import: import a draft or item screenshot from Photos/Files, run OCR, and let the user confirm detected heroes/items.
6. Meta Data: refresh cached public data for hero roles, lanes, tier signals, win/pick/ban rates, counters, synergies, and item references.

## Platform

Target a native iOS app built with SwiftUI.

Initial target:

- iPhone-first layout.
- Portrait orientation optimized for one-handed taps.
- Local-first storage so the app works during draft even if the network is weak.
- No MLBB overlay or live game reader.
- Optional network refresh for public hero/meta data.

## Data Sources

The app will use a data-source adapter layer so sources can be replaced without rewriting the recommendation engine.

Allowed source types:

- Official public Mobile Legends hero pages, such as `mobilelegends.com/hero`, for hero roster and role/lane details where accessible.
- Public MLBB statistics pages such as `mlbb.io`, if permitted by their public access patterns and terms, for tier, win-rate, pick-rate, ban-rate, matchup, counter, synergy, item, and emblem signals.
- A local curated rules file for counter logic, itemization logic, and patch/meta weighting.
- User-provided screenshots processed locally or through an explicit OCR module.

The app will cache fetched data with attribution and last-updated timestamps. It will not scrape logged-in pages, bypass access controls, or depend on private endpoints.

## Recommendation Engine

The recommendation engine should combine matchup logic with meta weighting.

Inputs:

- User lane: Gold, EXP, Mid, Roam, or Jungle.
- Optional chosen hero.
- Enemy heroes.
- Ally heroes, if available.
- Enemy items, if mid-game.
- Situation flags such as fed jungler, heavy CC, burst magic, all physical, sustain/heal, shield-heavy, or late-game scaling.
- Cached meta stats and curated patch weights.

Outputs:

- Best pick and two alternatives for the selected lane.
- One-sentence reason for each hero.
- Six-item build for the chosen or recommended hero.
- One-sentence purpose for each item.
- Explicit item counters against enemy heroes or threats.
- Mid-game item swaps when enemy builds or fed threats are known.
- Recommended battle spell.
- Recommended emblem setup.

Scoring should stay explainable. The UI should show short reasons such as "wins lane into immobile marksmen", "anti-heal needed for Estes/Ruby", or "prioritize Athena's Shield against fed burst mage."

## UI Design

The app opens directly to the Draft Advisor, not a landing page.

Main tabs:

- Draft: lane picker, hero search, ally/enemy selection, saved comp chips, and recommendations.
- Items: hero build, counter-item swaps, enemy item input, and threat flags.
- Meta: tier list, hero statistics, counters, synergies, patch notes/last refresh.
- Library: heroes, items, emblems, saved comps, and user notes.

Draft screen:

- Compact lane segmented control at the top.
- Searchable hero grid with role filters.
- Enemy team row with up to five selected heroes.
- Recommendation panel pinned below inputs.
- "Import Screenshot" action that opens the photo picker and then a confirm-detected-results screen.

Visual style:

- Dense, game-assistant layout for fast scanning.
- Dark interface with distinct role colors and readable contrast.
- Small cards only for repeated recommendation/result items.
- Buttons use familiar icons where possible.
- Text must remain readable on smaller iPhones without clipping.

## Screenshot OCR

Screenshot import is user-initiated.

Flow:

1. User taps Import Screenshot.
2. User chooses image from Photos or Files.
3. OCR attempts to detect hero names and item names.
4. App presents detected entries for confirmation.
5. Confirmed heroes/items populate the Draft or Items workflow.

If OCR fails, the app falls back to quick manual selection. OCR is a convenience feature, not the only input path.

## Privacy And Fair Play

The app will not collect MLBB credentials, precise location, contacts, photos beyond user-selected images, device identifiers, or hidden gameplay data.

The app will not:

- Read another app's memory.
- Inspect MLBB network traffic.
- Detect live game state without user input.
- Add an in-game overlay.
- Automate gameplay.
- Hide from anti-cheat or platform detection.

The app will:

- Use public data sources where allowed.
- Attribute third-party/public data sources.
- Cache data locally with refresh timestamps.
- Let users delete saved comps, screenshot-derived data, and local notes.

## Architecture

Suggested modules:

- `AppShell`: SwiftUI app entry, tabs, shared navigation.
- `DraftFeature`: lane selection, hero pickers, saved comps, recommendation panel.
- `ItemsFeature`: build view, enemy item input, counter swaps.
- `MetaFeature`: tier list, stats, counters, synergies, refresh state.
- `LibraryFeature`: hero/item/emblem browser and saved user notes.
- `AdvisorCore`: recommendation scoring, counter logic, build rules, spell/emblem rules.
- `DataSources`: official/public data adapters, cache, and attribution.
- `OCRImport`: photo picker, Vision-based text recognition, confirmation UI.
- `Persistence`: local storage for cached data, saved comps, notes, and preferences.

Keep the recommendation engine independent from SwiftUI so it can be unit-tested with sample drafts and enemy item states.

## Error Handling

- If public data refresh fails, use the last cached data and show the last successful update date.
- If no cached data exists, use bundled starter data.
- If screenshot OCR returns low confidence, mark detections as "Needs confirm" and keep manual selection available.
- If a hero/item name is ambiguous, show the closest matches rather than auto-selecting silently.

## Testing

Core tests:

- Recommendation scoring for each lane.
- Counter-item suggestions for common threats: heavy CC, burst magic, physical burst, sustain/heal, shields, and fed carries.
- Build generation for selected heroes.
- Saved comp persistence.
- Data refresh fallback to cache.
- OCR confirmation behavior with sample text fixtures.

UI checks:

- iPhone small-screen layout does not clip text.
- Draft flow can be completed quickly with taps.
- Screenshot import failure still leaves a usable manual path.

## Milestones

1. Native iOS scaffold with tabs, bundled hero/item data, and manual draft inputs.
2. AdvisorCore with hero recommendations, six-item builds, spell, and emblem output.
3. Counter-item mid-game workflow and threat flags.
4. Saved comps and local persistence.
5. Screenshot import and OCR confirmation.
6. Public data refresh adapters with cache, attribution, and last-updated timestamps.

