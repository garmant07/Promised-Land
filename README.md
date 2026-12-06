# Promised Land

An iOS app where reading the Bible grows an island. Everything (reading progress, the island,
journeys, the journal) stays on the device and works offline. The complete American Standard
Version (ASV), King James Version (KJV) and Berean Standard Bible (BSB) are built into the app.
NIV, NLT and CSB load from
[API.Bible](https://docs.api.bible) one chapter at a time.

## Setting up the API.Bible key

The key is never committed. It lives in `Secrets.xcconfig`, which is gitignored.

1. Get a key: sign in at https://api.bible. Your key is in the top right corner of the dashboard.
2. In the project folder (next to `Config.xcconfig`), copy the example:
   ```sh
   cp Secrets.example.xcconfig Secrets.xcconfig
   ```
3. Open `Secrets.xcconfig` and replace the placeholder with your key, with no quotes:
   ```
   API_BIBLE_KEY = 0123456789abcdef0123456789abcdef
   ```
4. Build and run. (If Xcode was open, clean the build folder once: Product → Clean Build Folder.)

How it gets into the app: `Config.xcconfig` (the app target's base configuration) does
`#include? "Secrets.xcconfig"`, and `Info.plist` has `APIBibleKey = $(API_BIBLE_KEY)`.
`APIBibleService.fromBundle()` reads it.

**Without a key** the app still builds and runs with the three complete built-in translations.
ASV remains the default and every chapter works offline.

Note: a key built into an app can be extracted from the app bundle by a determined person.
API.Bible's docs advise against putting keys in client-side code. For a public release, consider
a small server that holds the key and forwards chapter requests.

## Bible text

- **Translations**: ASV, KJV and BSB are built in and always available offline. NIV, NLT and CSB
  come from API.Bible. On first run with a key the app calls `GET /bibles?language=eng` and finds
  each API translation by abbreviation (Bible ids are never hard-coded). A translation that isn't
  on your API plan is hidden, and Settings → Bible text says so. Pick one in Settings or in the
  reader's toolbar; the choice is remembered.
- **Default**: new installs and installs without an available API translation use ASV. Existing
  saved translation choices are kept when that translation is available.
- **Built-in translations**: one bundled JSON resource per book is loaded only when a chapter from
  that book opens. Built-in text never uses the network or the `Application Support/BibleText/`
  cache. Every chapter ends with that translation's notice.
- **Fetching**: one chapter at a time, only when opened
  (`GET /bibles/{id}/chapters/{BOOK.N}?content-type=text&include-notes=false…`). The
  translation's copyright notice from the response is shown at the end of every chapter.
- **API cache**: each opened API.Bible chapter is saved on the device per translation, with its fetch date
  (`Application Support/BibleText/<NIV|NLT|CSB>/<book>.<chapter>.json`). It's used for 30 days,
  then refreshed when online; offline the saved copy is always shown. Whole Bibles are never
  downloaded from API.Bible. Reading-time word counts and quick questions use text already on the
  device, never the network.
- **Offline, nothing saved**: an API translation falls back to the built-in ASV. Selecting ASV,
  KJV or BSB directly is always fully offline.
- **Errors**: rate limits (429) and a rejected key (401, or 403 "Invalid API key") get clear messages.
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
