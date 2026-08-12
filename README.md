# Toggl Earnings

A free, open-source Flutter app that turns your [Toggl Track](https://toggl.com/track/) time entries into a clear earnings overview. Paste your API token, set an hourly rate, pick a period, and see how much you worked — and what that work is worth.

> **Free & open source.** Use it, fork it, change it. No accounts beyond your own Toggl token. No analytics, no paywall.

---

## Table of contents

1. [Why this exists](#why-this-exists)
2. [What it does](#what-it-does)
3. [Features](#features)
4. [Limitations](#limitations)
5. [Requirements](#requirements)
6. [Getting started](#getting-started)
7. [Toggl setup](#toggl-setup)
8. [Project structure](#project-structure)
9. [Privacy](#privacy)
10. [License](#license)

---

## Why this exists

Toggl Track is excellent for logging hours. It is less convenient when you only want a quick answer to:

- How many hours did I work this month?
- What does that equal at my hourly rate?
- What did an average working day earn?

Official reports and exports cover a lot of ground, but a lightweight personal view — rate × hours, filtered by month, on your phone — is still something many freelancers and contractors assemble by hand (spreadsheets, mental math, screenshots).

**Toggl Earnings** fills that gap: a small Android-oriented Flutter client that reads your time entries from the Toggl API and calculates earnings locally from the hourly rate you configure.

---

## What it does

1. Stores your Toggl **API token** (secure storage) and **hourly rate** (plus currency).
2. Loads time entries for a chosen period only when you tap **Load data** (no silent background sync).
3. Summarizes total time (`HH:mm` and decimal hours), total pay, and average earnings per active day.
4. Lists entries grouped by day, with pull-to-refresh.

Data never leaves your device except for requests you trigger to Toggl’s servers. The app does not host a backend.

---

## Features

- Secure API token storage and configurable hourly rate (CZK / EUR / USD)
- Time entries via Toggl Track API (`/me/time_entries` for recent ranges; Reports API v2 for longer history)
- Period filters: **Current month**, **Last month**, **Custom month**, **All Time** (up to ~5 years, fetched in yearly chunks)
- Summary card: time tracked, total earnings, average per day
- Day-grouped list with duration and per-entry earnings
- Explicit load button — the API is called only on demand
- UI states: loading, error, empty, not configured

---

## Limitations

Please read these before relying on the app for invoicing or payroll:

| Limit | Detail |
| --- | --- |
| **Single flat hourly rate** | One rate for all entries. No per-project, per-client, or overtime rates. |
| **Not accounting software** | Estimates earnings as `hours × rate`. Ignores taxes, VAT, fees, retainers, and fixed-price work. |
| **Running timers** | Only finished entries with positive duration are included. |
| **API constraints** | Short ranges use `/me/time_entries` (~last 90 days). Longer ranges use Reports API v2 (max ~1 year per request; “All Time” is chunked and capped at about 5 years back). |
| **Network required** | Loads live from Toggl; there is no offline cache of historical entries. |
| **Platform focus** | Built and documented primarily as a Flutter Android app; other platforms may work via Flutter but are not the main target. |
| **Unofficial** | Not affiliated with or endorsed by Toggl. Subject to Toggl API availability and rate limits. |
| **Your token, your responsibility** | Anyone with your API token can access your Toggl data. Keep it private; revoke it in Toggl if it leaks. |

---

## Requirements

- [Flutter](https://docs.flutter.dev/get-started/install) SDK (see `pubspec.yaml` for the Dart SDK constraint)
- A [Toggl Track](https://toggl.com/track/) account and API token
- Network access to `api.track.toggl.com`

---

## Getting started

```bash
flutter pub get
flutter run
```

On first launch, enter your API token and hourly rate, choose a period, then tap **Load data**.

---

## Toggl setup

1. Open Toggl Track → **Profile Settings** → **API Token**.
2. In the app, paste the token and set your hourly rate (e.g. CZK/h).
3. Auth is HTTP Basic: username = API token, password = `api_token`.

Official docs: [Toggl Track API](https://engineering.toggl.com/docs/).

---

## Project structure

```
lib/
  models/       # TimeEntry, AppSettings, DateFilter, EarningsSummary
  services/     # Toggl API client + settings persistence
  providers/    # Riverpod state
  screens/      # Home + Settings
  widgets/      # UI components
  utils/        # Formatting helpers
```

---

## Privacy

- The API token is stored with platform secure storage.
- Hourly rate and currency are stored in local preferences.
- No third-party analytics or crash reporting is bundled by this project.
- The only remote calls are to Toggl’s Track API when you load data.

---

## License

This project is **free and open source** under the [MIT License](LICENSE). You may use, study, modify, and redistribute it for personal or commercial purposes.

**Disclaimer:** Toggl Earnings is provided as-is, without warranty. Double-check figures before you invoice or report income. Toggl® is a trademark of its respective owners; this app is an independent community project.
