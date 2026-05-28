# cavepathy-compress

**Trigger:** `/cavepathy-compress <filepath>`

Compresses a natural-language file to cavepathy style in place.

---

## Procedure

1. Verify the target file exists and is a natural-language format (`.md`, `.txt`, `.typ`, `.tex`). Refuse if it is a code file (`.py`, `.js`, `.ts`, `.json`, `.yaml`, `.yml`, `.sh`, etc.).
2. Skip if the file is a `.original.md` backup — never compress backups.
3. Create a backup: copy `FILE.ext` to `FILE.original.ext` before modifying.
4. Compress the file in place (see rules below).
5. Report: lines before → lines after, estimated token reduction.

---

## What to Preserve (never touch)

- Code blocks (fenced with ` ``` ` or indented)
- Inline code (backtick-wrapped)
- URLs and hyperlinks
- File paths and shell commands
- YAML / TOML front matter
- Markdown structure: headings, lists, tables, blockquotes, horizontal rules
- Technical terms and proper nouns

---

## What to Compress

Only natural-language prose paragraphs and list item text (not structure, not code).

Apply full cavepathy compression:
- Drop articles: a / an / the
- Drop filler: just / really / basically / actually / simply
- Drop pleasantries and hedging
- Fragments acceptable
- Short synonyms preferred
- `→` for causality

---

## Safety

- Never modify: `.py`, `.js`, `.ts`, `.jsx`, `.tsx`, `.json`, `.yaml`, `.yml`, `.toml`, `.sh`, `.bash`, `.zsh`, `.env`, or any file under `node_modules/`, `.git/`
- If a backup (`.original.ext`) already exists, warn the user and ask before overwriting
- If compression would reduce the file by less than 5%, report "minimal compression gain — file may already be concise" and make no changes
