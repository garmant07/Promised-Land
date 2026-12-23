# Reports

The coding agent saves a full report here after every investigation, build checkpoint, review and fix.
Claude reads them from this folder, so nobody has to copy and paste them into a chat.

- **Name:** `stage-<number>-<investigation|build|review|fix>-<YYYY-MM-DD-HHmm>.md`
- **Never overwrite** an earlier report. A follow-up gets a new file.
- **Never include** secrets, keys, real journal text, or NIV, NLT, CSB or ESV verse text.

The full rules are in `AGENTS.md` §9.
