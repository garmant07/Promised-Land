# Stage 31 online chapter fixtures

Captured 5 Dec 2026 for John 3 and Psalm 23. These files contain Scripture responses only,
with no request headers or keys. Tests never contact either service.

- API.Bible: NIV11 78a9f6124f344018-01, NLT d6e14a625393b4da-01, CSB a556c5305ee15c3f-01.
  JSON, notes off, titles and verse numbers on. Response `data` is retained, telemetry omitted.
- ESV: Crossway `/v3/passage/html/`, headings and verse numbers on; footnotes, API copyright,
  passage references, chapter numerals, CSS and audio links off. Only `passages` is retained.

The full publisher notices are centralized in the app's BibleNotices.swift.
