# Campusly

> A college ERP where teachers publish notes against the syllabus, with attendance, placements and fees in one place.

- Built by: [Ritesh Dhekane](https://ritesh-dhekane.github.io/)
- Status: In progress
- Role: Solo developer
- Built with: React, TypeScript, Vite, Cloudflare Workers, Hono, D1, R2, Queues, Terraform, PWA
- Type: SaaS, Web apps

- [Project page](https://ritesh-dhekane.github.io/work/campusly)
- [Demo](https://ritesh-dhekane.github.io/media/demos/campusly.mp4)

Problem: Colleges run on a patchwork of registers, spreadsheets and WhatsApp groups, and students never know which notes, notices or deadlines are meant for their class.

## The problem

Most colleges run on a mix of registers, spreadsheets, WhatsApp groups and an old ERP that staff avoid.
Teachers type the same information in three places, students miss notices meant for them, and the HOD
learns about low attendance or a lagging syllabus at the end of the term, when it is too late to act.

Campusly started from a HOD's feedback after a demo of 2AM Notes Pro: notes are useful, but a college wants
its **own teachers** to write them, against its own syllabus, inside the tool they already use every day.

## What I built

One web app for the whole academic year, built around the people who do the work: teachers, students,
parents, HODs, the college admin and the placement officer. It works on a phone as well as a laptop, in light
and dark mode, and installs like an app.

- **Teachers:** their timetable, a lecture plan tied to the syllabus, notes against each syllabus point,
  attendance in a few taps, assignments, marks, practicals and mini-projects.
- **Students:** today's lectures, what is due, attendance and marks (if the college allows it), notes and
  assignments for their class only, events and placement drives they are eligible for.
- **HOD and college admin:** syllabus coverage, attendance and marks analytics per class and subject, exam
  scheduling, people and academic structure, college branding, and an audit log of every important change.
- **Placement officer:** drives with eligibility rules, students' résumés and public GitHub links (with
  consent), a transparent rule-based score, shortlists and CSV export.
- **Running a college:** leave requests, fees and receipts, library, hostel and a read-only parent view.

## How it works

- **Cloudflare, one Worker per environment.** A Hono API and the React single-page app ship together from
  one Worker, with D1 for data, R2 for files and Queues for background jobs such as notifications.
- **Monorepo.** API, web app and shared types live in one pnpm workspace; typecheck, lint, format check,
  tests and build all run before a change goes in.
- **Roles, not screens.** Permissions are role assignments scoped to a college, department and class, so one
  person can be both college admin and HOD, and a visiting teacher can switch between colleges.
- **Installable.** A service worker keeps the timetable and notes available offline, and web push delivers
  notices to the phone.

## Interesting parts

- **Multi-tenant from day one.** Organization → college → department → class. Every row carries its
  organization and college, and every query goes through a scoped helper, so one college can never read
  another's data.
- **A way out of the shared database.** A tenant export script writes one organization's rows as ordered
  inserts, and Terraform describes a per-organization setup, so a large customer can move to its own
  database without changing the app.
- **Right audience by default.** Every notice, note and assignment reaches only the classes it targets, and
  notifications fan out in batches so large audiences stay inside D1's query limits.
- **Transparent placement scores.** The score shows its breakdown and tips instead of a black-box ranking.
- **A demo college anyone can try.** One-click logins for each role, with the demo data rebuilt every night.

## What I learned

The hard part of an ERP isn't any single screen, it's who may see what. Settling tenancy and roles first gave
every later module (fees, library, hostel, placements) the same foundation to build on. Campusly is
still in development and not public yet; the source is private.
