# Personal "LLM wiki" knowledge base: starter kit (summary notes)

As of 2026-11-29. Kit v1.0.0, sent in chat as work-kb-starter-kit.zip. The full guide is the Claude Doc "Knowledge base starter kit: getting started" (https://claude.ai/artifact/S6Fhb3LZgmRrEfPDRZDvqL), also in the kit as GETTING-STARTED.md.

## Decisions (user, 2026-11-29)
- **Structure:** one repo with a folder per stream. Streams: shared, xva-desk (XVA desk & data), reg-capital (CCR & reg capital), deal-reviews, plus example (fictional Contoso Bank; delete after practice).
- **Version control:** local git only, no remote. `kb backup` writes a git bundle to %OneDriveCommercial%\KB-backup and keeps 10. The repo stays outside OneDrive.
- **Content:** nothing internal in the kit. Stream scopes are generic and the worked example is fictional.

## Design
- **Pattern:** Karpathy "LLM Wiki" (Apr 2026). raw/ holds immutable sources, wiki/ holds the pages Copilot writes, and AGENTS.md is the schema. Each stream keeps an index.md, log.md, overview.md and open-questions.md.
- **Page types:** concept, entity, process, data, decision, analysis, source, overview.
- **Front matter:** flat YAML (title, type, stream, status draft/verified/superseded, sources, updated, last_verified).
- **Rules in AGENTS.md:**
  - sources first, with inline citations to raw files
  - raw is read-only
  - the wiki explains and does not hold the numbers (figures only as dated examples)
  - CONFIRM plus an open question for anything uncertain; conflicting sources are kept, not resolved silently
  - pages stay draft until the owner verifies them
  - work stays in the stream; shared knowledge goes in shared
  - pages are never deleted, only superseded
  - ask before big changes
- **Skills** (.github/skills): kb-ingest (5 sources per session, summary first, then pages, index and log), kb-query, kb-lint (runs kb lint, then semantic checks, then a verification queue), kb-capture (the owner's words go to raw/notes as user-note).
- **tools/kb.py** (Python 3.8+, standard library only):
  - setup restores dot-files from kit/factory, because dot-folders get lost in zip transfers
  - selftest runs 30 checks
  - new-stream, home, status, search (BM25), lint, verify
  - convert handles txt/md (with --split by regex), docx (headings, lists, tables, comments, tracked changes, images), pptx, xlsx/csv (60x26 snapshot), eml, msg (extract-msg, encoding retry), mht/html (OneNote "Single File Web Page"), vtt (Teams), and pdf (pypdf)
  - optional engine: markitdown
  - publish copies pages to %OneDriveCommercial%\KB-publish\<stream>\ for M365 Copilot Notebooks (one file per page, or --mode bundles, --ext txt)
  - backup writes the git bundle
- **Inbox subfolders** set the source kind: emails, meetings, onenote, docs, notes, sheets. Folders starting with _ are ignored. A date at the start of a file name sets doc_date. Originals move to raw/_originals (gitignored) and duplicates are detected by sha256.
- **.vscode/settings.json:** edits to raw/, inbox/, AGENTS.md, .github/, tools/ and kit/ need manual approval. kb status, search and lint are auto-approved where org policy allows.

## Facts checked for the guide (public sources, Nov 2026)
- **OneNote desktop** exports a page or section via File > Export as Word (.docx), PDF or MHT. A whole notebook exports only as PDF, XPS or a package. The web app exports one page at a time, as PDF.
- **Outlook:** classic Outlook can Save As .msg, .txt, .htm or .mht (not .eml), and drag-and-drop makes .msg. New Outlook and OWA Save as / Download gives .eml.
- **Teams:** transcripts download from Recap as .docx or .vtt (organisers and co-organisers by default).
- **Copilot Notebooks:** .md references since Aug 2026, and .txt is supported. Licensed users get the first 300 references grounded; Copilot Chat users can add 50. Folders can be added, and references stay current.
- **VS Code settings** used: chat.tools.terminal.autoApprove and chat.tools.edits.autoApprove.
- **Agent Skills spec:** name is 1-64 characters [a-z0-9-] and must match the folder; description is at most 1024 characters.

## Open / next
- On the work laptop: run setup and selftest, install extract-msg and pypdf from the mirror, and fill in each STREAM.md.
- Confirm that the org allows AGENTS.md, agent skills and terminal auto-approval in VS Code, and Work IQ MCP (registry-managed) if wanted later.
- Possible additions: Word export for publish; a "what changed this month" skill; a librarian custom agent.
