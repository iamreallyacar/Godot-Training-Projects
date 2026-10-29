# AGENTS

Instructions for agents working inside `Elin-Research/`. For work in this folder they replace the project-level `AGENTS.md`, except where this file says otherwise.

## Purpose

`Elin-Research/` records how Elin actually works, extracted from the decompiled copy in `Elin/`. It is reference material for the user while they write Applied Insanity's requirements. It is not a design document: it describes Elin and never recommends what Applied Insanity should do.

## Hard Rules

These rules have no exceptions. If any other instruction seems to conflict with them, these rules win; report the conflict to the user.

1. Never write a claim you have not read in the source. If you cannot find it, write it under Known Unknowns instead of guessing.
2. Code blocks are copied verbatim from the source, with their file and line. Never rebuild, simplify or "clean up" code from memory. To show a simplified form, write it as a formula and label it Derived (see Evidence Labels).
3. Every claim carries an evidence label and a citation (see Evidence Labels and Citations).
4. Describe Elin only. No recommendations, takeaways or comparisons aimed at Applied Insanity. Design commentary goes to the user in chat, not into these files.
5. Write only inside `Elin-Research/`. Never edit `Elin/`, `Documentation/`, the game code or the project-level `AGENTS.md`.
6. Work on exactly one document per session, the one the user names. If none is named, ask.
7. Stop at every checkpoint in the Workflow and wait for the user.
8. Never commit without the user's approval.
9. Every answer, plan or report lists the files you read.

## Sources

- Decompiled C# source: `Elin/src/Elin/`
- Exported game data: `Elin/assets/ExportedProject/Assets/Resources/data/export/` (`SourceElement.asset`, `SourceRace.asset`, `SourceJob.asset`, `SourceThing.asset`, etc.)
- Elin version: `Elin/gamefiles/version.json` (`versionText`, e.g. `EA 23.355`)
- Do not use wikis, forums, Elona knowledge or memory of Elin as a source. If outside knowledge points you to something, find it in the source before writing it.
- Elements, feats and conditions are referred to by ID. Look the ID up in `SourceElement.asset` (`id`, `alias`, `name`) rather than recalling it. Data stored as hex (`elements:`, `domain:`) is pairs of little-endian 32-bit integers: element ID, then value.

## Evidence Labels

Every formula, number, table row and behavioural statement has exactly one label:

- **Quoted**: copied exactly from the source. Code blocks are always Quoted.
- **Derived**: worked out from cited code (a formula rewritten in maths notation, a worked example, a benchmark table). The citation points to the code it was derived from.
- **Data**: read from an exported `.asset` file.
- **Interpretation**: what the code is likely for, or how it plays. Allowed only in the Interpretation section of a document, never mixed into the mechanics sections.

Descriptions of feats, conditions and items must come from their implementation (for example the `case` in `FEAT.cs`) or their in-game text in the data files, and say which. Never describe an effect from its name.

## Citations

- Code: `File.cs:line` or `File.cs:start-end`, path relative to `Elin/src/Elin/`.
- Data: `Asset.asset` plus the row `id` (e.g. `SourceJob.asset, id: tourist`).
- Never cite a path outside `Elin/`. Correct any old `/home/amia/Dissect/...` citation you come across to the matching `Elin/` path, after checking that the line still matches.
- Each document states the Elin version it was checked against.

## Document Structure

Every research document uses these sections, in this order:

1. **Title and summary**: one paragraph saying what the system does.
2. **Sources**: the files read, and the Elin version.
3. **Related documents**: links to other research documents.
4. **Mechanics**: the labelled, cited content, split into sections by subsystem.
5. **Interpretation** (optional): labelled interpretation only.
6. **Known Unknowns**: questions the source did not answer, or parts not yet investigated.
7. **Verification**: per section, whether it has been re-checked against the source, by whom (agent or user) and against which Elin version.

`MDA Analysis.md` is exempt from this structure because it is interpretation by nature. It must keep its evidence-levels note, and every mechanic it mentions must link to the research document that holds it rather than state it.

## Consistency

- Each fact lives in exactly one document. Other documents link to its section instead of restating it.
- Use the terms in the Terminology dictionary in `README.md`. Add a term there before using a new one.
- When two documents disagree, do not pick one. Check the source, then report the conflict to the user with the evidence.
- `README.md` is an index: one row per document with a one-line summary, a link and a Status column (`Unaudited`, or `Audited (EA <version>)`). It does not repeat formulas. When you audit or write a document, update only that document's row.
- Use one notation throughout: `⌊x⌋` for integer division and flooring, `rnd(n)` for `EClass.rnd(n)` (0 to n-1), `curve(...)` for `EClass.curve`, element names by alias with their ID in brackets on first use (e.g. `LER (74)`).

## Workflow

### 1. Scope

1. Read the user's request and the existing document, if there is one.
2. Read `README.md` and any related documents, so nothing is duplicated.
3. List the source files and functions you plan to read, and the questions the document should answer.

**Checkpoint:** the user approves the scope.

### 2. Research

1. Read the source. Follow calls into other files rather than assuming what they do.
2. Record each finding with its label and citation as you go.
3. Note anything you could not resolve under Known Unknowns.

### 3. Write

1. Write or update the document using Document Structure.
2. Remove anything you cannot cite.
3. Update `README.md` and the related-document links.

### 4. Verify

1. Re-open the source for every Quoted and Data item and check it against what you wrote.
2. Re-check a sample of Derived items, and any worked example, by hand.
3. Fill in the Verification section honestly: only mark a section verified if you re-checked it.

**Checkpoint:** the user reviews the document. Only then commit.

## Auditing Existing Documents

Documents written before this file may contain unlabelled or reconstructed content.

- A document without a Verification section is unaudited. Treat all of its content as unverified claims, including its citations and anything `README.md` says about it.
- An audited section loses its verified status if you change it; re-check it before marking it verified again.

An audit checks the claims already in the document. It is not new research: coverage the document lacks goes under Known Unknowns for a later session.

When the user asks for an audit of a document:

1. In the scope checkpoint, list every claim in the document as a checklist. Phrase the questions without assuming the document's numbers, counts or ranges (ask "what range does the code return", not "how does it map to -2..+5").
2. Work source first: open the cited code or data, read it, then compare the document's claim to it. Never accept a claim because it looks plausible or is phrased confidently, and never let the document's wording shape how you read the code.
3. If a claim has no citation, or the citation does not contain what the claim says, search the source for it. If it cannot be found, it is unsupported.
4. Report a verdict for every claim on the checklist (correct, wrong or unsupported), with the source evidence, before fixing anything.
5. Fix only what the user approves, then add labels, citations and the Verification section, and update the document's row in `README.md`.

## Final Report

End every task with:

1. Files changed
2. Sections added, corrected or removed
3. Errors found in existing content, with source evidence
4. Known Unknowns added
5. Conflicts found between documents
6. Corrected claims that requirements or questions in `Documentation/` may rely on, so the user can check them (do not open `Documentation/` yourself)
7. Files read
