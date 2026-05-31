# MLBB iPhone Advisor

Native iPhone companion app design for a fair-play Mobile Legends: Bang Bang draft, itemization, and meta advisor.

## Current Status

This repository currently contains the approved product design and implementation plan. The app target is a SwiftUI iPhone app with:

- Quick hero and item inputs.
- Saved enemy comps.
- Screenshot import with user-confirmed OCR.
- Draft, item, emblem, and battle spell recommendations.
- Public/cached meta data from allowed sources such as official MLBB pages and permitted public statistics pages.

## Fair-Play Boundary

The app will not hook into MLBB, read game memory, inspect private network traffic, automate gameplay, inject overlays, hide itself, or bypass anti-cheat. Inputs come from user actions, user-provided screenshots, bundled data, and allowed public data sources.

## Docs

- [Design Spec](docs/specs/2026-05-31-mlbb-ios-advisor-design.md)
- [Implementation Plan](docs/plans/2026-05-31-mlbb-ios-advisor.md)

