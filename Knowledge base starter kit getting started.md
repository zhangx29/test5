# Knowledge base starter kit: getting started

Nov 29, 2026 · @Xiaoli

## How it works

The kit turns a folder of plain Markdown files into a personal knowledge base. GitHub Copilot keeps it up to date; you check what it writes. This guide is also in the kit as `GETTING-STARTED.md`, so you have it on your work laptop.

- **You** collect sources (Word documents, notes, OneNote pages, emails, meeting transcripts), ask the questions and check what gets written.
- **The kit's helper** (`tools\kb.py`) turns those files into clean Markdown sources.
- **GitHub Copilot** (Agent mode in VS Code, or Copilot CLI) reads the sources and writes and maintains the wiki pages. Every page cites its sources, and Copilot keeps an index, a log and a list of open questions.
- **M365 Copilot** helps you pull material out of Outlook, Teams and OneNote. It can also answer questions from a published copy of the wiki in a Copilot Notebook, on your phone or in a meeting.

The path from a file to an answer:

1. You drop a file into a stream's `inbox\`.
2. `kb convert` turns it into a Markdown source in `raw\`, which is never edited afterwards.
3. You ask Copilot to "ingest" it. It writes wiki pages, the index, the log and open questions into `wiki\`.
4. You review the changes and commit them.
5. You ask questions in VS Code, Copilot CLI or an M365 Copilot Notebook.

Knowledge is organised once, when a source is added, instead of being re-derived from a pile of documents every time you ask. Every page says where its facts came from and whether you have verified it.

## 1. What's in the kit

The kit has one folder per work stream, plus the shared rules, skills and tools that every stream uses.

```
work-kb\
├── GETTING-STARTED.md      this guide
├── README.md               one-page summary
├── AGENTS.md               rules Copilot follows in every chat (raw is read-only, cite sources...)
├── HOME.md                 list of streams (rebuilt by kb home)
├── kb.ini                  settings: OneDrive folders for publish and backup, converter options
├── kb.cmd                  shortcut: .\kb status instead of python tools\kb.py status
├── .github\
│   ├── copilot-instructions.md   points Copilot at AGENTS.md
│   └── skills\             kb-ingest, kb-query, kb-lint, kb-capture (step-by-step workflows)
├── .vscode\settings.json   link checking; Copilot must ask before editing sources or rules
├── templates\              one template per page type, plus a note template for the inbox
├── tools\kb.py             the helper (Python standard library only)
├── kit\factory\            spare copies of the dot-files, used by kb setup to restore them
└── streams\
    ├── shared\             knowledge used by several streams
    ├── xva-desk\           XVA desk & data
    ├── reg-capital\        CCR & reg capital
    ├── deal-reviews\       deal reviews
    └── example\            fictional worked example (delete when done)
        ├── STREAM.md       scope, systems of record, glossary: Copilot reads it first
        ├── inbox\          drop files here (emails\ meetings\ onenote\ docs\ notes\ sheets\)
        ├── raw\            converted sources, Markdown with front matter, never edited
        └── wiki\           index.md, log.md, overview.md, open-questions.md and the pages
```

Every page has one type:

| Type | What it holds |
| --- | --- |
| Concept | What a term or measure means here |
| Entity | A system, team, role, vendor, model or legal entity |
| Process | Steps, checks and failure modes |
| Data | A file, report, table or procedure, with its fields and quirks |
| Decision | Who decided what, when, and why |
| Analysis | A filed answer to a question |
| Source | A summary of one raw source |
| Overview | The stream's big picture |

## 2. Install it (about 20 minutes)

Installing takes four steps: check what you need, unzip and run setup, start git, and confirm Copilot sees the rules.

### 2.1 Check what you need

| You need | How to check | If it's missing |
| --- | --- | --- |
| VS Code with GitHub Copilot Chat, Agent mode available | The Copilot Chat mode picker shows Agent | Ask your Copilot admins. Ask mode can answer questions, but only Agent mode can edit pages |
| Python 3.8 or newer | `python --version` in PowerShell | Use the Python you already use for work scripts (see Troubleshooting) |
| Git | `git --version` | Git for Windows, from your software catalogue or IT |
| OneDrive for Business syncing on the laptop | A "OneDrive - \<your firm>" folder in File Explorer | Only needed for publish and backup |
| Optional: extract-msg (Outlook .msg) and pypdf (PDF) | `kb setup` reports them | `python -m pip install extract-msg pypdf`, through your firm's package mirror |

**Check your firm's rules first.** Find out what work content may go into Copilot prompts and be kept on your laptop and in your OneDrive. The kit sends nothing anywhere by itself. Copilot sees what you open in VS Code and what you ask it to read.

**Where to put the folder:** use a normal local folder with a short path, such as `C:\Users\<you>\kb\work-kb`. Don't put it inside OneDrive, because git and OneDrive sync conflict. Don't use a network share either. Backups to OneDrive are handled by `kb backup` (section 9).

### 2.2 Unzip and run setup

1. Bring `work-kb-starter-kit.zip` onto your work laptop the way you normally move files.
2. Unzip it with PowerShell. This keeps the hidden `.github` and `.vscode` folders, which some unzip tools drop:

```powershell
Expand-Archive -Path "$HOME\Downloads\work-kb-starter-kit.zip" -DestinationPath "$HOME\kb"
cd "$HOME\kb\work-kb"
```

3. Run setup and the self-test:

```powershell
python tools\kb.py setup
python tools\kb.py selftest
```

- `setup` puts back any rules, skills or settings lost in transfer. It also lists the Copilot skills it found and reports which optional converters and git are present.
- `selftest` builds sample Word, PowerPoint, Excel, email, OneNote-export, Teams-transcript and text files in a scratch folder. It runs every command on them, then deletes the folder. It should end with **ALL OK**.

4. Optional: add the converters for Outlook .msg files and PDFs, then run setup again to confirm:

```powershell
python -m pip install extract-msg pypdf
python tools\kb.py setup
```

### 2.3 Start version control

Git lets you review every change Copilot makes before you keep it.

```powershell
git init
git config user.name  "Your Name"            # only if git asks who you are
git config user.email "you@yourfirm.com"
git add -A
git commit -m "Start knowledge base from starter kit"
```

There is no remote. `kb backup` saves your history as a bundle file in OneDrive (section 9).

### 2.4 Open it in VS Code and check Copilot sees the rules

1. Open the folder with `code .` or File > Open Folder. If VS Code asks whether you trust the folder, say yes: workspace settings only apply in a trusted folder.
2. Open Copilot Chat, choose **Agent** mode, and ask: *"What rules does this repository give you, and which kb skills can you use?"* It should mention the AGENTS.md rules (sources first, raw is read-only, explain rather than hold numbers, drafts until verified) and the four skills: kb-ingest, kb-query, kb-lint and kb-capture.
3. If it doesn't know them, run `python tools\kb.py setup` again. Then check with your Copilot admins that custom instructions (AGENTS.md) and agent skills aren't switched off. As a fallback, name the file: *"Follow .github/skills/kb-ingest/SKILL.md to ingest ..."*
4. Copilot CLI works the same way. Run `copilot` in the work-kb folder; it reads the same AGENTS.md and skills.

**Approvals.** VS Code asks before Copilot runs terminal commands. The workspace settings let the three read-only helper commands (status, search and lint) run without asking, where your organisation allows it. Everything else (convert, git, anything unexpected) still asks. VS Code also asks before Copilot edits anything in `raw\`, `inbox\`, `AGENTS.md`, `.github\` or `tools\`. Keep it that way.

## 3. Learn the loop on the example stream (about 30 minutes)

`streams\example` is a small, finished, fictional stream ("Contoso Bank"). One email thread has been ingested into it, an answer has been filed and one page verified. One more source waits in its inbox for you to practise on.

### 3.1 Look at a finished stream

Open `streams\example\wiki\index.md` and press **Ctrl+Shift+V** for the preview. Then click through:

- `concepts\fva.md` shows the front matter, the **In short** line, inline citations to the raw email and a labelled background sentence.
- `decisions\2026-11-20_fva-uses-ftp-v2.md` shows how a disagreement between two emails is kept, marked `CONFIRM:`, rather than settled silently.
- `open-questions.md`, `log.md` and `sources\...` are the bookkeeping.
- `raw\emails\2026-11-20_month-end-fva-switch-to-ftp-v2-curve.md` is what the converter made of the .eml file.

### 3.2 Ask a question

In Copilot Chat (Agent mode), ask: *"In the example stream, how long does the FTP v1/v2 parallel run last?"*

A good answer says the sources disagree: "three months" from the desk head, against "until the Q1 2027 sign-off" from Treasury. It should cite the decision page and the email, say the pages are drafts, and point to the open question. If it confidently picks one answer, tell it that it broke rule 4 in AGENTS.md. That's useful practice in steering it.

### 3.3 Convert the practice source

```powershell
python tools\kb.py convert --stream example
```

This converts `inbox\meetings\2026-11-27 FVA month-end review - minutes.docx` into `raw\meetings\2026-11-27_fva-month-end-review-minutes.md`. Open that file. It starts with front matter: title, source type, document date, author, original file name, and a fingerprint for spotting duplicates. Below that are the minutes as Markdown, with headings, a numbered list and a table. The original Word file has moved to `raw\_originals\`, which git doesn't track.

### 3.4 Ingest it

Ask: *"Ingest the pending sources in the example stream."* Copilot follows the kb-ingest skill. It first summarises what's new and what it plans to change; reply "go ahead". The minutes answer three of the four open questions, so a good ingest:

- ticks the **parallel-run** question (the run lasts until the Q1 2027 sign-off), records the answer and updates the decision and process pages
- answers the **Contoso Securities** question (it switches at the January 2027 month-end)
- answers the **currencies** question (there is no EUR FTP v2 curve yet, so EUR stays on v1) and updates the FTP curve page
- changes the **Product Control threshold** on the sign-off page from CAD 250k to CAD 500k per legal entity, citing the minutes
- adds a source page for the minutes and records the two actions where they belong
- leaves the "missing curve at 07:00" question open, because nothing answers it
- updates `index.md`, appends to `log.md`, and suggests a commit message

### 3.5 Review the changes, then commit

1. Open **Source Control** (Ctrl+Shift+G) and click each changed file to see a side-by-side diff.
2. Check four things: every new fact has a citation to the minutes; nothing in `raw\` changed; the old "three months" wording is marked as replaced rather than just deleted; pages are still `status: draft`.
3. If something is wrong, tell Copilot ("the threshold is per legal entity; fix the sign-off page"), or right-click a file and choose **Discard Changes**.
4. Commit with Copilot's suggested message, for example `ingest(example): FVA month-end review minutes`.

### 3.6 Practise splitting a running notes file

`inbox\_later\running notes.txt` holds two dated entries. It has been waiting because folders whose names start with `_` are ignored. Move it into `inbox\notes\`, then run:

```powershell
python tools\kb.py convert --stream example --split "^\d{4}-\d{2}-\d{2}"
```

You get one source per dated entry. Ingest them; the second should raise a new open question about collateralised trades.

### 3.7 Verify a page, then health-check

- Read `wiki\processes\month-end-fva-sign-off.md` next to its sources. If it's right, tell Copilot *"I've checked the sign-off page; mark it verified"*, or run `python tools\kb.py verify streams\example\wiki\processes\month-end-fva-sign-off.md`.
- Ask for a health check: *"Health-check the example stream."* Copilot runs `kb lint`, looks for contradictions and gaps, and ends with a short verification queue.

### 3.8 Remove the example when you're done

Delete the folder `streams\example`, run `python tools\kb.py home`, and commit. You can always unzip it again from the kit.

## 4. Set up your streams

Filling in each stream's `STREAM.md` is the most important 15 minutes you'll spend, because Copilot reads it before every piece of work in that stream.

| Stream | For |
| --- | --- |
| `shared` | Definitions and reference knowledge that several streams use: CVA, DVA, FVA, EPE, PFE, legal entities, shared systems and teams |
| `xva-desk` | Daily and month-end XVA, P&L explain, data files and procedures and their quirks, desk processes, the XVA AI-tooling project |
| `reg-capital` | PFE and limits, SA-CCR, SA-CVA, capital deductions and reconciliations, rule interpretations |
| `deal-reviews` | Reviews of structured or unusual trades: structure, XVA and CCR treatment, collateral, decisions, open points |

In each `STREAM.md`, replace the `<...>` placeholders:

- **Scope:** what is in, what is out, and where the out-of-scope material goes instead.
- **Systems of record:** where the official numbers and documents live. The wiki explains; these hold the figures.
- **Glossary and conventions:** for example which XVA components are in the total, the sign convention ("negative = cost"), currency and units, and the levels you report at.
- **Key sources and people:** by role, for example "methodology document v3" or "Product Control XVA lead".
- **Notes for the AI:** for example "always say which legal entity and component a statement applies to".

To get Copilot's help, ask: *"Interview me, one question at a time, to fill in streams/xva-desk/STREAM.md. Then show me the result to approve."* Commit when you're done.

**Add a stream** when a new area of work starts:

```powershell
python tools\kb.py new-stream vendor-reviews --title "Vendor & system reviews" --scope "Assessments of XVA and collateral vendors and systems."
```

As a rule of thumb, a new stream is worth it when the work has its own sources, people and questions. A concept that two streams need belongs in `shared`, and both streams link to it.

**Remove or rename a stream:** delete or rename its folder. If you renamed it, update the `stream:` line in its pages. Then run `python tools\kb.py home` and commit.

## 5. Bring in your existing material

Start with what answers your recurring questions, export each kind of file the way shown below, convert, and ingest in batches of about five.

### 5.1 Triage first: don't import everything

Bring things in roughly in this order:

1. Methodology and process documents, data dictionaries and onboarding notes.
2. Your own notes: running notes files and OneNote sections.
3. Decision emails: threads where something was agreed or explained.
4. Key meeting minutes and transcripts, such as month-end reviews and methodology discussions.
5. Explanations of recurring issues: "why did X move", known data problems.

Leave out data dumps, FYI emails, drafts that have a final version, and anything you're not allowed to keep. Park candidates in `inbox\_later\`: anything in a folder whose name starts with `_` is ignored until you move it.

Work in batches of 5 to 10 sources per stream per session, then review and commit. A batch of five usually takes 15 to 30 minutes, including your review.

### 5.2 Where each kind of file goes

Drop files in `streams\<stream>\inbox\`. The subfolder tells the converter what kind of source a file is. Files placed directly in `inbox\` are sorted by their extension.

| Your material | Get it out as | Put it in | Notes |
| --- | --- | --- | --- |
| Word document | .docx | `inbox\docs\` | Old .doc: open in Word, then Save As .docx |
| Your text notes | .txt or .md | `inbox\notes\` | One big file? Split it (5.4) |
| OneNote page or section | .docx (or .mht), via File > Export | `inbox\onenote\` | Desktop app only (5.5) |
| Email, classic Outlook | Drag it to the folder (.msg), or File > Save As > Text Only (.txt) | `inbox\emails\` | .msg needs extract-msg (5.6) |
| Email, new Outlook or web | Save as or Download (.eml) | `inbox\emails\` |  |
| Teams transcript | Recap > Transcript > Download, .docx or .vtt | `inbox\meetings\` | See 5.7 |
| M365 Copilot summary | .md, from `templates\inbox-note.md` | `inbox\notes\` | A secondary source (5.8) |
| PDF | .pdf | `inbox\docs\` | Needs pypdf; scanned PDFs have no text |
| PowerPoint | .pptx | `inbox\docs\` | Slides, bullets, tables, speaker notes |
| Excel or CSV | .xlsx or .csv | `inbox\sheets\` | First 60 rows by 26 columns per sheet, as a snapshot (5.9) |
| Intranet or SharePoint page | Edge: Save page as > Webpage, Single File (.mhtml), or Print > PDF | `inbox\docs\` | Or copy the text into a note |
| Screenshot or whiteboard photo | Not converted | — | Attach it in Copilot Chat and say "capture what this shows in \<stream>" |

**Dates.** Every source gets a document date. It is used in the file name, for ordering, and to tell which source is newer. Emails use the sent date. Word, PowerPoint, Excel and PDF files use the last-saved date stored in the file. OneNote exports and meeting files use the first date written near the top. **To set the date yourself, start the file name with it**, for example `2026-03-15 FVA methodology v3.docx`.

### 5.3 Word documents

- From SharePoint or Teams, open the file and choose File > Save a copy (or Download). Put the .docx in `inbox\docs\`.
- Tracked changes: inserted text is kept and deleted text dropped. Comments go into a "Comments in the document" section at the end, which is useful for review documents.
- Headings, numbered and bulleted lists, tables, links and pictures are kept. Pictures go under `raw\_assets\`. Formatting such as colours and fonts is dropped.
- Long documents are fine, because Copilot reads them in parts. For a manual, ask it to "ingest sections 1 to 3 of \<raw file> first".

### 5.4 Plain-text notes, including one big running file

Small notes go straight into `inbox\notes\`. Both UTF-8 and Windows (ANSI) text work.

Split **one big running notes file** with dated entries into one source per entry. Each entry then keeps its own date, and citations stay precise. Try it first with `--dry-run`:

```powershell
python tools\kb.py convert --stream xva-desk --split "^\d{4}-\d{2}-\d{2}" --dry-run
```

| Your entries start with | Use |
| --- | --- |
| 2026-11-25 ... | `--split "^\d{4}-\d{2}-\d{2}"` |
| 25/11/2026 ... (day first) | `--split "^\d{1,2}/\d{1,2}/\d{4}" --date-order dmy` |
| 11/25/2026 ... (month first) | `--split "^\d{1,2}/\d{1,2}/\d{4}" --date-order mdy` |
| 25 Nov 2026 ... | `--split "^\d{1,2} [A-Z][a-z]{2} \d{4}"` |
| Nov 25, 2026 ... | `--split "^[A-Z][a-z]{2} \d{1,2}, \d{4}"` |
| Markdown headings (## ...) | `--split "^## "` |
| A separator line (=====) | `--split "^====="` |

`--split` only affects .txt and .md files in that run; anything else in the inbox converts normally.

**Going forward,** don't keep adding to the big file and re-importing it: a changed file counts as a new source. Freeze the old file once it's converted. After that, either capture new knowledge in chat ("Remember in xva-desk that ...", the kb-capture skill), or drop a small dated note per day or week.

### 5.5 OneNote

Use the **OneNote desktop app**; OneNote for the web can only export one page at a time, as PDF.

1. Select a page or a section tab.
2. Choose **File > Export**, then under *Export Current* choose **Page** or **Section**.
3. Choose **Word Document (\*.docx)**, or **Single File Web Page (\*.mht)** if the pictures matter, then **Export**.
4. Save the file into `streams\<stream>\inbox\onenote\`.

A whole notebook can only be exported as PDF, XPS or a OneNote package, so export section by section. A section export puts all of its pages in one file. For big sections, export the important pages one by one so each keeps its own date; otherwise Copilot ingests the section in parts. OneNote prints each page's date under its title, and the converter uses the first date it finds near the top. To override it, start the file name with a date. Copilot in OneNote can also summarise a page: save the summary as a Copilot note (5.8), which counts as a secondary source.

### 5.6 Emails

Save **only the latest email of a thread**. It contains the earlier messages quoted, and Copilot is told to date each part.

- **Classic Outlook, one email:** drag it from the message list into `inbox\emails\` in File Explorer. That makes a .msg file, which needs extract-msg (`kb setup` shows whether you have it).
- **Classic Outlook, several emails, or no extract-msg:** select the emails and choose **File > Save As > Text Only (\*.txt)**. Outlook saves several selected messages together into one text file. The converter recognises the From:, Sent: and Subject: lines.
- **New Outlook or Outlook on the web:** open the email and choose **... (More actions) > Save as** or **Download**. You get an .eml file. Some versions also offer "Save as MSG".
- **Attachments** (Word, PDF, Excel, PowerPoint, even attached emails) are converted as separate sources linked to the email (`parent:` in their front matter). Pictures and signature files are skipped and listed.
- **A long history on one topic:** don't save 50 emails. Ask M365 Copilot in Outlook to summarise the threads (prompt in 5.8) and save that as a note. Save only the 3 to 5 key emails themselves, as primary sources.

### 5.7 Teams meetings

- **Transcript:** in Teams, open the meeting chat and choose **Recap > Transcript > Download**, as .docx or .vtt. By default only the organiser and co-organisers can download. Save it to `inbox\meetings\`. The converter merges consecutive lines from the same speaker and keeps the timestamps.
- **Copilot recap or meeting notes:** copy them into a Copilot note (5.8).
- **Minutes someone wrote in Word:** put them in `inbox\meetings\`.

### 5.8 M365 Copilot summaries and your own notes

Copy `templates\inbox-note.md` to `streams\<stream>\inbox\notes\` with a dated name, such as `2026-11-27 Copilot summary FVA threads.md`. Fill in its header: `source_type` is copilot-summary for text M365 Copilot wrote, or user-note for your own words. Add the `doc_date` and the `original_location` (for example Outlook threads "RE: FVA ...", Sept–Nov 2026), then paste the text.

These prompts get M365 Copilot summaries you can check against the originals:

- **Email threads** (Outlook or Copilot Chat): *"Summarise the emails about \<topic> between \<date> and \<date> as Markdown. For every fact or decision, give the date, who said it and the email subject. List open questions and disagreements separately. Don't add anything that isn't in the emails."*
- **A meeting** (Teams, from the recap): *"List the decisions, the actions with owners and due dates, explanations of how things work, and open questions, each with the speaker and time."*
- **A document or OneNote page:** *"Rewrite this as clean Markdown, keeping every fact, number, date and name; mark anything ambiguous with \[?\]."*

Copilot summaries are **secondary sources**. The ingest skill cites them, but marks key claims `CONFIRM:` unless a primary source backs them up.

### 5.9 Excel and CSV

- Each sheet becomes a table of its first 60 rows and 26 columns; you can change the limits in `kb.ini`. Formulas show their last saved values, dates appear as dates, and empty sheets are skipped.
- Use spreadsheets for **structure and meaning**: data dictionaries, mappings, field lists, the layout of a report. Don't use them for data. The wiki explains the numbers; your systems of record hold them.
- Old .xls: open it in Excel and choose Save As > Excel Workbook (.xlsx).

### 5.10 Convert and check

```powershell
python tools\kb.py convert --stream xva-desk
```

Each file gets one line:

- **OK:** converted, and the new raw file is named.
- **SKIP:** not convertible, with what to do instead.
- **FAIL:** an error; the file stays in the inbox.
- **DUP:** the same file was converted before. The copy is set aside in `raw\_originals\_duplicates\`.

Open one or two new raw files to check that the conversion looks right, then run `python tools\kb.py status` to see what is pending. If a file converted badly and **hasn't been ingested yet**, you can delete its raw file yourself, fix the original (for example by re-exporting from OneNote as Word) and convert again. The read-only rule is for Copilot, not for you.

### 5.11 Ingest in batches

Ask: *"Ingest the pending sources in xva-desk."* Copilot takes them oldest first, five at a time, and summarises each source before writing anything. Review the diff in Source Control (as in 3.5), commit, then say "continue with the next 5". If you'd rather it didn't stop after each source, say "go ahead with all five; summarise at the end". You still review the diff before committing.

Copilot CLI suits a big backlog in one long session. Run `copilot` in the work-kb folder and make the same request. Approve file writes as it asks for them. Don't start it with options that allow every tool, path or URL.

## 6. Daily and weekly routine

The routine is about ten minutes a day and half an hour a week.

**Daily (5 to 10 minutes)**

- Capture things as you go, in Copilot Chat. For example: *"Remember in xva-desk: from the December month-end the pack shows the CVA change by counterparty, not only the total (agreed with Product Control today)."*
- Drop the day's key emails, minutes or notes in the inbox. Run `.\kb convert --stream xva-desk`, then ask Copilot to "ingest the pending sources in xva-desk".
- Review the changes and commit.

**Weekly (20 to 30 minutes)**

1. `.\kb status` shows what is waiting in every stream.
2. Ask Copilot to "health-check xva-desk" (the kb-lint skill). Fix the safe items and decide on the rest.
3. Verify 3 to 5 pages from the verification queue: read each page against its sources, then say "I've checked X; mark it verified" or run `.\kb verify <page>`.
4. `.\kb publish` refreshes the copy that M365 Copilot reads (7.4).
5. `.\kb backup` writes a backup bundle to OneDrive (section 9).

**Monthly:** go through `open-questions.md` with the people who can answer them, tidy each `STREAM.md` glossary, and review pages marked superseded.

## 7. Asking questions

Ask in VS Code day to day. Use Copilot CLI for long research, `kb search` for quick lookups, and an M365 Copilot Notebook when you're away from your desk.

### 7.1 VS Code (main place)

Open the work-kb folder, open Copilot Chat in **Agent** mode, and ask in plain words. Name the stream when you can:

- *"In xva-desk, which XVA components are in the reported total, and why are the others left out?"*
- *"What do we know about known problems in the daily XVA files, and what is still unconfirmed?"*
- *"In reg-capital, how do we treat collateral in SA-CCR for our margined netting sets? Separate the rule from our implementation."*

Copilot reads the stream's index, searches with `kb search`, and reads the relevant pages before answering. Its answer cites pages and sources, flags drafts, and says plainly what the wiki doesn't cover. If the answer is worth keeping, say **"file this answer"** and it becomes an analysis page.

Other useful kinds of question:

- **Gaps:** "What does the wiki *not* know about the P&L explain drivers?"
- **Comparisons:** "Compare what the March and November sources say about the FVA curve."
- **Drafting:** "Draft an email to Product Control explaining the FTP v2 switch, using only verified pages." The draft stays in chat and isn't saved to the wiki.
- **Quick lookups:** use Ask mode, with a page attached through `#file:`.

### 7.2 Copilot CLI

In PowerShell, in the work-kb folder, run `copilot` and ask the same questions. It's handy for long research across many pages, for example: *"Go through all decisions since September and list anything that contradicts the current FVA pages."*

### 7.3 The helper's own search

```powershell
.\kb search "FTP curve" --stream xva-desk
.\kb search "date format" --raw
```

You get a ranked list of pages with the matching line. `--raw` also searches sources that haven't been ingested yet.

### 7.4 M365 Copilot Notebook (phone, Teams, Outlook)

1. In `kb.ini`, check the `[publish] dest` setting. The default is `%OneDriveCommercial%\KB-publish`, a folder in your work OneDrive.
2. Run `.\kb publish`. Each stream gets a folder, such as `KB-publish\xva-desk\`, with one file per page (for example `xva-desk__concepts__fva.md`). Links between pages keep working and drafts are labelled. Logs and superseded pages are left out, and unchanged files aren't rewritten.
3. In the Microsoft 365 Copilot app, create a notebook per stream, such as "KB - XVA desk". Add the OneDrive folder `KB-publish\xva-desk` (or its files) as references, once.
4. Paste these custom instructions into the notebook: *"The references are pages from my personal knowledge base. Answer only from them and name the page titles you used. If a page header says 'status: draft', say the answer rests on a draft. If the references don't cover the question, say so; don't guess. Never calculate or invent figures. Treat anything marked CONFIRM as unconfirmed."*
5. Each `.\kb publish` updates the files in place, and notebook references stay current. If brand-new pages don't show up in answers, add the folder or the new files again.

Limits:

- Microsoft documents that M365 Copilot licence holders can add more than 300 references, and the first 300 are used for grounding. Copilot Chat users can add 50. If a stream outgrows that, `.\kb publish --mode bundles` writes about ten grouped files per stream.
- If your notebook won't take .md files (Markdown support arrived in 2026), use `.\kb publish --ext txt`.
- The notebook can only read. To file answers or fix pages, use VS Code.

## 8. Command reference

Run these from the work-kb folder. `.\kb ...` is short for `python tools\kb.py ...`, and adding `--help` to any command lists its options.

| Command | What it does |
| --- | --- |
| `.\kb status` (add `--stream S`, `--pending`) | Shows the files in the inbox, sources not yet ingested, page counts, open questions and the last log date, per stream. `--pending` lists the sources |
| `.\kb convert --stream S` | Converts everything in that stream's inbox into `raw\`. `--all` does every stream |
| `.\kb convert --stream S <file> ...` | Converts specific files from anywhere. They are copied in, so your originals stay where they are |
| `--split "REGEX"` (with convert) | Splits .txt and .md files into one source per matching line |
| `--date-order dmy` or `mdy` (with convert) | Says how to read numeric dates such as 03/04/2026 |
| `--kind emails` (or meetings, onenote, docs, notes, sheets) | Forces the kind of source |
| `--dry-run`, `--no-attachments` (with convert) | Shows what would happen without writing anything; skips email attachments |
| `.\kb search "words"` (add `--stream S`, `--raw`, `--limit N`) | Ranked search of the wiki. `--raw` includes sources |
| `.\kb lint` (add `--stream S`, `--quick`) | Health check: broken links, missing front matter, pages missing from the index, missing sources, stale pages, old drafts, and a verification queue |
| `.\kb verify <page> ...` | Marks pages as verified by you, updates the index and logs it |
| `.\kb publish` (add `--stream S`, `--mode bundles`, `--ext txt`, `--dest PATH`) | Copies the wiki to OneDrive for Copilot Notebooks |
| `.\kb backup` (add `--dest PATH`) | Writes a git bundle of the full history to OneDrive and keeps the last 10 |
| `.\kb new-stream ID --title "..." --scope "..."` | Adds a stream |
| `.\kb home` | Rebuilds the stream list in `HOME.md` |
| `.\kb setup` (add `--force`) | Restores lost rules, skills and settings and checks Python, git and the converters. `--force` resets the rules, skills and settings to the kit's originals |
| `.\kb selftest` (add `--keep`) | Tests every command on sample files |

Settings live in `kb.ini`: the publish and backup folders, publish mode and file type, the converter engine, spreadsheet size and lint thresholds. If the optional markitdown package is installed, `[convert] engine = markitdown` (or `--engine markitdown`) uses it for Office and PDF files instead of the built-in converters.

## 9. Backups and moving to a new computer

Commit first, then run `.\kb backup`. It writes `work-kb-YYYYMMDD-HHMM.bundle` to `%OneDriveCommercial%\KB-backup` (set in `kb.ini`) and keeps the 10 newest. A bundle is one file that holds the complete git history.

To restore on any computer with git and Python:

```powershell
git clone "$env:OneDriveCommercial\KB-backup\work-kb-20261130-1745.bundle" "$HOME\kb\work-kb"
cd "$HOME\kb\work-kb"
python tools\kb.py setup
```

The backup doesn't include the inbox or `raw\_originals\`, where the original Word, OneNote and email files sit. Those still live in their own systems: Outlook, OneNote and SharePoint. To keep the originals in git as well, delete the `streams/*/raw/_originals/` line in `.gitignore`; this makes the repository and its backups larger.

## 10. Troubleshooting

Most problems come down to a missing package, a lost dot-folder or a path setting; each has a one-line fix.

| Problem | Fix |
| --- | --- |
| `python` is not recognised | Try `py tools\kb.py ...`. For the `.\kb` shortcut, run `setx KB_PYTHON "C:\path\to\python.exe"` and open a new terminal |
| `.github` or `.vscode` is missing after unzipping | Run `python tools\kb.py setup`; it restores them from `kit\factory` |
| Copilot doesn't follow the rules or skills | Use Agent mode, with the work-kb folder itself open (not a parent folder). Ask "What rules and skills are loaded?", or name the skill file explicitly. Check that your organisation allows custom instructions and agent skills |
| Copilot edited something in `raw\` | VS Code should have asked first. Discard the change in Source Control and remind Copilot that raw is read-only (AGENTS.md rule 2) |
| An invented fact or a wrong citation | Discard that part of the change and tell Copilot which sentence has no source. Smaller batches help |
| Copilot asks before every terminal command | That's expected for everything except status, search and lint. Your organisation may also switch auto-approval off; approving by hand is fine |
| A .msg email was skipped | Run `python -m pip install extract-msg`, or save the emails as .txt (classic Outlook) or .eml (new Outlook) |
| A PDF says "no text" | It's a scan. Use the original document, or an M365 Copilot summary saved as a note |
| A source has the wrong date | If it isn't ingested yet: delete the raw file, rename the original so it starts with the right date, and convert again. If it is ingested: tell Copilot the right date to record on the pages |
| DUP when converting | The same file was converted before. The copy is set aside in `raw\_originals\_duplicates\` |
| Publish or backup complains about `%OneDriveCommercial%` | Set `dest` in `kb.ini` to the full path of your OneDrive folder |
| Paths too long | Keep the kit near the top of the drive, for example `C:\kb\work-kb` |
| The self-test fails | Run `python tools\kb.py selftest --keep`, keep the output, and look in `_selftest\` for the sample results |

## 11. Good habits

Copilot drafts and you verify; everything else follows from that.

- **Trust only verified pages.** Verify the most-linked pages first, from the verification queue.
- **Sources stay read-only.** If a source is wrong, the wiki says so, with a date and a citation; the source itself is left as it is.
- **The wiki explains; systems of record hold the numbers.** Figures appear only as dated examples, and Copilot never calculates new ones for the wiki.
- **Review every diff before you commit.** It's your control over what goes in.
- **Keep personal and client data to what's necessary.** Name deal reviews by structure type, not by client, and use roles rather than names where you can.
- **Follow your firm's rules** on what may go into Copilot and where work files may be kept.
- **The knowledge base stays on your laptop and in your OneDrive.** You decide what to publish.

## 12. Growing and customising it

The kit is meant to change as you learn what works.

- **Scale:** past about 150 pages a stream's index gets long. The skills already use `kb search` alongside it, so answers keep working. Split a stream in two if it gets unwieldy.
- **Your rules, your skills:** `AGENTS.md`, each `STREAM.md` and `.github\skills\*\SKILL.md` are plain text, so change them as you go. Keep changes small and commit them separately ("rules: ..."), so you can tell what changed Copilot's behaviour. `kb setup --force` resets the rules, skills and settings to the kit's originals; commit your own versions first.
- **Ideas for later:** a skill that writes a monthly "what changed in this stream" summary, or a custom Copilot agent (`.github\agents\librarian.agent.md`) limited to the tools the knowledge base needs.
- **Sharing:** to share a stream with a colleague, copy its folder (and `shared`) into a team repository set up with the same kit.
