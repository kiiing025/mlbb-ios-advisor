# MLBB iPhone Advisor

Native iPhone companion app design for a fair-play Mobile Legends: Bang Bang draft, itemization, and meta advisor.

## Current Status

This repository now targets Expo/React Native so it can be developed from Windows and opened on an iPhone with Expo Go. The app includes:

- Quick hero and item inputs.
- Saved enemy comps.
- Screenshot import, with OCR left as a later adapter for EAS dev builds or a cloud OCR service.
- Draft, item, emblem, and battle spell recommendations.
- Public/cached meta data from allowed sources such as official MLBB pages and permitted public statistics pages.

## Run On iPhone

Install Expo Go from the App Store, then run:

```powershell
npm install
npm start
```

Scan the QR code with your iPhone camera or Expo Go. Keep your PC and iPhone on the same Wi-Fi network.

## Development Checks

```powershell
npm test
npm run typecheck
```

## Fair-Play Boundary

The app will not hook into MLBB, read game memory, inspect private network traffic, automate gameplay, inject overlays, hide itself, or bypass anti-cheat. Inputs come from user actions, user-provided screenshots, bundled data, and allowed public data sources.

## Docs

- [Design Spec](docs/specs/2026-05-31-mlbb-ios-advisor-design.md)
- [Implementation Plan](docs/plans/2026-05-31-mlbb-ios-advisor.md)

