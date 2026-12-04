# BUILD — Stage 29: Finishing a chapter

**Branch:** `stage-29-finish-chapter` (up to date with `main` after stage 28). If it isn't checked out, or the
tree has uncommitted changes, stop and tell Rome. Never commit signing changes; if your work must change
`project.pbxproj`, tell Rome first.

## 0. Read first
1. `AGENTS.md`; `NOTES.md` entries on the reading gate, questions, reflections, the island reveal and stages 27–28.
2. `Design/BibleReader/README.md`, **`DESIGN_SPEC.md` §6** (rewritten for this stage), §1 and §3.
3. **Open every image** for this stage in all three themes, and its `source/*.dc.html` (exact copy, sizes, colours):
   `screens/1-reading-flow/`: `PolishEnd`, `Reflection`, `Missed`, `ReflectWrite` (new), `Complete`.
4. Code: `ReadingViews.swift` (`ChapterReaderView`: end-of-chapter area, `startChapterReadMoment`, `countRead`,
   `finishedReading`, `SessionFinishButton`), `HoldToFinishButton.swift` (`HoldToFinishButton`,
   `ChapterReadCover`), `ReadingQuestionView.swift` and the three question views
   (`MultipleChoiceQuestionView`, `TrueFalseQuestionView`, `FillInBlankQuestionView`,
   `MultipleChoiceAnswerState`), `ReadingGate.swift`, `RevealPlan.swift`, the book scene data
   (e.g. `genesis_scene.json`, `SceneSystem`) and `PlaceData.swift`.

## 1. What stays exactly the same
- Every gate rule: the timer, Strict mode (Kids default to Strict), when Skip appears, "I read this in my own
  Bible", `recordRead` / `markLatestChecked`, `needsCheck`, undo last read, the journal save rules.
- The hold-to-finish timing (1.5 s) and the `ChapterReadCover` flood between hold and questions.
- The island reveal logic. It already saves up changes, so reading on before returning loses nothing.
- No SwiftData changes. Rereading's look and rules are stage 30 — keep today's reread behaviour.

## 2. Build
1. **End card** (`PolishEnd`): replace today's end-of-chapter buttons with the card: next growth step picture
   + "Finish to grow your <Place>" + the step's line (work out what *this* chapter would build — the next
   growth step for this book, using the same scene/Place data the reveal uses; if a book has no picture for
   it, use the Place's own art), **Hold to finish**, and the small row: "I read this in my own Bible" (existing
   flow) and "Skip to <Book> <N+1> ›" (moves to the next chapter in place without counting this one; hidden
   on a book's last chapter). Keep "Undo last read" and the read-count line for already-read chapters,
   styled to the card. Copyright notice stays under the text as now.
2. **Question sheet** (`Reflection`): restyle `ReadingQuestionView` to the mockup in all three themes —
   island picture header, 3 progress dots, ✕ = back to reading, Skip only when Strict is off, the card,
   answer rows, **Check answer**. Apply the same card and rows to true/false and fill-in-the-blank.
3. **Wrong answer** (`Missed`): mark "Answer" and "Your pick"; show "Not quite. Here's where it is:" with the
   question's verse in the selected translation (from the question's reference). **Read it again** returns to
   that verse in the reader and resumes the same question set afterwards; **Next question** continues.
   *This replaces today's "Try again / Show answer" step (Rome approved the mockup).* The chapter counts after
   the 3rd question as today.
4. **Written reflection** (`ReflectWrite`): restyle today's reflection card for chapters without questions —
   prompt, text box, "Saved privately in your journal.", the journal row (existing picker and new-journal
   sheets), **Save and count it** (≥ 2 characters). Note-save failure still counts the chapter.
5. **Chapter read** (`Complete`): instead of closing straight to the island after counting, show this screen:
   check, "3 questions answered" (or "Reflection saved"), "<Book> <N> is read", the built card (picture, "Built
   in your <Place>", the step line, "<Book> · X of Y"), chips (+1 volume only on a first read, Chapter sown,
   streak days), **Next: <Book> <N+1> →** (opens it in the same reader) and **See it built on my island**
   (closes reading so the reveal plays, as `finishedReading` does today), plus the "Keep reading?" line.
   Last chapter of a book: Next is hidden; See it built stays.
6. All of it uses the reader theme tokens; nothing may move the reading text or trigger the controls'
   show/hide (§3 rules from stage 27).

## 3. Tests (Swift Testing)
- Skip link hidden on a book's last chapter; Skip button only when Strict is off; Kids profile stays Strict.
- Wrong answer → Next question continues; after 3 questions the chapter counts exactly once.
- Read it again returns to the question set at the same question.
- Reflection with < 2 characters can't be saved; a failing note save still counts.
- Complete: +1 volume only on a first read; Next hidden on the last chapter; See it built closes reading.
- The "next growth step" text matches what the reveal shows for that chapter, for a few books.
- Contrast pairs for the new screens in all three themes. Full suite passes (if it stalls, erase the simulator
  and rerun from the command line); separate pre-existing failures.

## 4. Report back (AGENTS.md §9)
What changed; files; which mockups you matched in each theme and any differences; tests and totals; Clay
screenshots of the end card, a question, a wrong answer, a written reflection and Chapter read. Device steps
for Rome:
1. Read Genesis 1 to the end: the end card shows the next growth step; hold to finish.
2. Answer one question wrong: the verse shows; try Read it again, then Next question.
3. Chapter read: tap Next: Genesis 2, read it, then See it built — both chapters' growth plays on the island.
4. Turn Strict on: Skip disappears. Open a chapter with no questions: the written reflection appears.

Suggested commit message: `Reader: new chapter finish, questions and chapter-read screen`.
