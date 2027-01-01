# Jira task dashboard

> Jira tasks that need attention on one fast page, with phone widgets. Demo with sample tasks.

- Built by: [Ritesh Dhekane](https://ritesh-dhekane.github.io/)
- Status: Demo
- Role: Solo developer
- Built with: JavaScript, Cloudflare Workers, Jira API, Java
- Type: Tools, Mobile

- [Project page](https://ritesh-dhekane.github.io/work/jira-dashboard)
- [Live site](https://ritesh-dhekane.github.io/jira-dashboard/)

Problem: Jira is slow on a phone when all you want to know is what needs attention today.

## The problem

Opening Jira on a phone to see what is due today takes too many taps.

## What I built

- **One page:** overdue, due soon, high priority and forgotten tasks, tasks by status, and a list with search and filters.
- **Widgets:** an iPhone widget through the Scriptable app, and a small Android app with a home screen widget.
- **A small Worker:** it serves the page and talks to Jira.

## Interesting parts

- **The login stays on the server.** The browser never receives the Jira token.
- **Read only.** It cannot create, change or delete anything in Jira.
- **Keeps working when Jira does not.** It shows the last data it has, marked with its age.

## Good to know

The demo shows invented tasks and is not connected to Jira. To use it for real, you run your own copy with your own Jira.
