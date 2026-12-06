# Promised Land

An iOS app where reading the Bible grows an island. Everything (reading progress, the island,
journeys, the journal) stays on the device and works offline. The complete American Standard
Version (ASV), King James Version (KJV) and Berean Standard Bible (BSB) are built into the app.
ESV loads from Crossway's ESV API. NIV, NLT and CSB load from
[API.Bible](https://docs.api.bible) one chapter at a time.

## Setting up Bible API keys

Keys are never committed. They live in `Secrets.xcconfig`, which is gitignored.

1. Get a key: sign in at https://api.bible. Your key is in the top right corner of the dashboard.
2. In the project folder (next to `Config.xcconfig`), copy the example:
   ```sh
   cp Secrets.example.xcconfig Secrets.xcconfig
   ```
3. Get an ESV key from https://api.esv.org. Open `Secrets.xcconfig` and fill in both values locally, with no quotes:
   ```
   API_BIBLE_KEY =
   ESV_API_KEY =
   ```
4. Build and run.

How it gets into the app: `Config.xcconfig` (the app target's base configuration) does
`#include? "Secrets.xcconfig"`, and `Info.plist` has `APIBibleKey = $(API_BIBLE_KEY)`.
`APIBibleService.fromBundle()` reads it. ESV uses `ESVAPIKey = $(ESV_API_KEY)` in the same way.

**Without a key** the app still builds and runs with the three complete built-in translations.
ASV remains the default and every chapter works offline.

Note: a key built into an app can be extracted from the app bundle by a determined person.
API.Bible's docs advise against putting keys in client-side code. For a public release, consider
a small server that holds the key and forwards chapter requests.

## Bible text

- **Translations**: ASV, KJV and BSB are built in and always available offline. ESV uses Crossway;
  NIV, NLT and CSB use fixed API.Bible IDs in `TranslationCatalog.apiIDs`. No runtime directory
  lookup is made. Keyed translations are available immediately; missing keys show Coming soon
  in the reader's grouped picker. The choice is remembered.
- **Default**: new installs and installs without an available API translation use ASV. Existing
  saved translation choices are kept when that translation is available.
- **Built-in translations**: one bundled JSON resource per book is loaded only when a chapter from
  that book opens. Built-in text never uses the network or the `Application Support/BibleText/`
  cache. Every chapter ends with that translation's notice.
- **Fetching**: one chapter at a time, only when opened. API.Bible uses JSON with source paragraph,
  heading and poetry styles. ESV uses HTML without API copyright/footnotes; notices are centralized
  in `BibleNotices`. Online translations never prefetch the next chapter or a whole book.
- **API cache**: each opened API.Bible chapter is saved per translation with its fetch date at
  `Application Support/BibleText/<NIV|NLT|CSB>/<book>.<chapter>.json`. Fresh copies avoid requests.
  At 30 days a copy expires and must refresh on opening; failed refreshes show ASV, never old text.
- **ESV cache**: `Application Support/BibleText/ESV/` keeps at most 500 verses across all saved
  chapters, removing least-recently-opened chapters before adding text. HTTP responses use an
  ephemeral session, so there is no second disk response cache.
- **Offline/errors**: recent saved chapters open offline. With no saved copy, a server error,
  rate limit or failed refresh shows built-in ASV with the selected translation's retry banner.
  Reading still counts. Selecting ASV, KJV or BSB directly is always fully offline.
- **Quotes**: use the selected translation only when its chapter is already saved; otherwise use
  ASV labelled ASV. Displaying a quote never downloads text. Word counts use saved/built-in text.
- **Usage**: DEBUG builds show API calls this month against the Starter plan's 5,000 in the reader
  and in Settings → Developer (which can also clear the cache).

## Tests

```sh
xcodebuild test -scheme "Promised Land" -destination 'platform=iOS Simulator,name=iPhone 17'
```
Bible text is tested with a mock `BibleService` and a mock HTTP transport. Tests never call the API.

## Imported chapter questions

The eight approved Markdown question exports live in `QuestionSource/`. To regenerate all 66
bundled book files after those documents change, run the one-time Markdown converter from the
repository root:

```sh
swift Tools/QuestionMarkdownImport/main.swift --source "Updated Questions" --output QuestionStaging
```

The converter writes one JSON file per book and a summary to staging; validate the staging output
before replacing the resources in `Promised Land/Questions/`. It is not part of the app target.
The export contains eight questions per chapter (three Easy, three Medium and two Hard), and the
quiz selects three of those eight questions when the reading check opens. Questions load lazily
one book at a time and fill-in word chips are created at quiz presentation time.

## Signing on your own Mac

Rome uses the defaults in `Config.xcconfig`: team `DDZ22PMRX2` and bundle ID
`com.Rome.PromisedLand`. The test target uses the same ID followed by `.tests`.
To sign with another account, copy `Local.example.xcconfig` to `Local.xcconfig`,
uncomment the two settings, and set your own team and bundle ID. For example,
Tyler's personal team is `SNB4Z68T65`. `Local.xcconfig` is gitignored; never commit
local signing settings or put them in the project file.
