# Stage 31 online chapter fixtures

Captured 5 Dec 2026 for John 3 and Psalm 23. These files contain Scripture responses only,
with no request headers or keys. Tests never contact either service.

- API.Bible: NIV11 78a9f6124f344018-01, NLT d6e14a625393b4da-01, CSB a556c5305ee15c3f-01.
  JSON, notes off, titles and verse numbers on. Response `data` is retained, telemetry omitted.
- ESV: Crossway `/v3/passage/html/`, headings and verse numbers on; footnotes, API copyright,
  passage references, chapter numerals, CSS and audio links off. Only `passages` is retained.

Stage 33 adds `Search_ESV.fixture` and `Search_API.fixture`: synthetic response-shape
fixtures with placeholder text, based on the providers' search documentation. They contain
no downloaded Scripture, credentials, headers, or telemetry. The tests never use the network.
Response shapes: [Crossway search](https://api.esv.org/docs/passage-search/) and
[API.Bible search](https://docs.api.bible/guides/search/).

The full publisher notices are centralized in the app's BibleNotices.swift.

`Search_FilterPages.fixture` contains synthetic paged ESV responses: late New Testament matches after 120 Old Testament hits, an exhausted empty testament, 100 displayed matches after 200 fetched hits, and the ten-call cutoff. No downloaded Scripture text.
