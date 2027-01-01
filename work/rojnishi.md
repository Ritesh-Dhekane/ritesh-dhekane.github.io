# Rojnishi

> An open source daily tracker for food, gym, cardio, tasks, notes and spending. Your diary stays on your device.

- Built by: [Ritesh Dhekane](https://ritesh-dhekane.github.io/)
- Status: Open source
- Role: Solo developer
- Built with: React, TypeScript, IndexedDB, PWA, Node.js, SQLite, MCP
- Type: Web apps, Open source

- [Project page](https://ritesh-dhekane.github.io/work/rojnishi)
- [Source code](https://github.com/Ritesh-Dhekane/rojnishi)

Problem: Tracking a day takes five apps, and each one wants an account and a copy of your life.

## The problem

Food in one app, the gym in another, money in a third, notes somewhere else. Each has its own account, and none
of them can show how a whole day went. Rojnishi (Marathi for a daily diary) keeps it all in one place.

## What I built

- **Today:** quick entry for the fields you choose, with goals marked by colour, icon and word.
- **Month view and charts:** every day at a glance, a view whose sky follows the time of day, and a chart for everything
  that can be counted.
- **Write with AI:** the app writes the text to paste into any chatbot, then checks the reply before saving.
- **Your data:** it works offline with no account. Export it, import it or delete it at any time.

## How it works

- **Device first.** Everything is saved in the browser. A copy in your own Google Drive, or on a small server you
  run, is optional and off until you connect it.
- **One merge for every copy.** Each record carries its own time and deletes leave a marker, so two devices can
  change the diary offline and still agree.
- **Ready for AI assistants.** A small local MCP server can read the diary, and writes only if you allow it.

## Good to know

The code is public under the MIT licence. A hosted version is not up yet; for now you can run it yourself in a minute.
