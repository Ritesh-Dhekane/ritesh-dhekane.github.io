# md2jira

> Write a project plan in Markdown and create every Jira epic and ticket in one go.

- Built by: [Ritesh Dhekane](https://ritesh-dhekane.github.io/)
- Status: Open source
- Role: Solo developer
- Built with: Node.js, Jira Cloud REST API, GitHub Pages
- Type: Open source, Tools

- [Project page](https://ritesh-dhekane.github.io/work/md2jira)
- [Live site](https://ritesh-dhekane.github.io/md2jira/)
- [Source code](https://github.com/Ritesh-Dhekane/md2jira)

Problem: Typing dozens of epics and tickets into Jira by hand is slow, and the plan ends up living in two places.

## The problem

Planning a project in Jira means typing the same thing twice: once in a plan you can read and discuss, and
again as dozens of epics and tickets, one form at a time. The plan and the board drift apart, and nobody
wants to retype ninety tickets after a planning session.

## What I built

md2jira is a small command-line tool that turns a Markdown plan into Jira Cloud issues. Headings become
epics, bullets become tickets, `(M)` sizes become story points, and `AC:` lines become acceptance criteria in
the ticket description. You write the plan once, check it with a dry run, then create everything in one go.
I built it for a real client plan and used it to create 90 issues from one file.

## How it works

- **Plain Markdown in, Jira out.** A short parser reads `## Epic` sections and `- **Ticket (M).**` bullets,
  with optional `AC:`, `Do:` and `Labels:` lines. Sections without tickets are skipped.
- **Safe by default.** Without `--apply` it only prints what it would create. `--only "Epic"` and `--max 2`
  let you try a couple of real issues first.
- **Never duplicates.** Every created issue key goes into a state file, so running the same plan again
  skips what already exists.
- **Rich descriptions.** Jira's REST API v3 doesn't take Markdown, so acceptance criteria and steps are
  converted to Atlassian Document Format (headed bullet lists).
- **No dependencies.** About 260 lines of plain Node 22 (built-in `fetch` and `node --test`); the API token
  is only read from the environment or a git-ignored `.env`.

## Interesting parts

- Story points are a custom field whose ID differs per Jira site, and some spaces hide it from the create
  screen. md2jira looks the field up by name, sends points with the new issue when it can, falls back to
  setting them right after creation, and if Jira refuses both it still creates the tickets and tells you to
  add the field and rerun with `--fix-points`.
- Works with both team-managed and company-managed spaces by linking tickets to epics through the `parent`
  field.
- One folder per Jira project, each with its own plan, config and state file, so the same tool serves several
  boards.

## What I learned

How much friction a tiny tool can remove when it's careful: a dry run, a small first test and a state file
make people comfortable pointing a script at a shared Jira board. The docs page shows a plan turning into
Jira issues, and the code is open source under the MIT license.
