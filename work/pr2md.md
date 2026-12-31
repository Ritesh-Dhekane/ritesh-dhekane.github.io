# pr2md

> Read Bitbucket pull requests as Markdown, in the terminal or from a coding agent.

- Built by: [Ritesh Dhekane](https://ritesh-dhekane.github.io/)
- Status: Open source
- Role: Solo developer
- Built with: Node.js, Bitbucket Cloud REST API, GitHub Pages
- Type: Open source, Tools

- [Project page](https://ritesh-dhekane.github.io/work/pr2md)
- [Live site](https://ritesh-dhekane.github.io/pr2md/)
- [Source code](https://github.com/Ritesh-Dhekane/pr2md)

Problem: Knowing where your pull requests stand means opening each one to check approvals, builds, tasks and comments.

## The problem

A pull request's status is spread over a web page: who approved it, whether the build passed, which tasks are
open, which comments still need an answer. With several repos that's a lot of tabs, and a coding agent
working in the terminal can't see any of it.

## What I built

pr2md is a small command-line tool that reads pull requests from Bitbucket Cloud and prints them as Markdown.
One command lists your open pull requests, another shows what is waiting for your review, and another prints
the comment threads grouped by file and line. It's the sibling of [md2jira](https://ritesh-dhekane.github.io/work/md2jira), in the other
direction, and I use it in my daily work.

## How it works

- **`pr2md prs`** lists open pull requests with reviewers, comments and open tasks. `--mine` and
  `--reviewing` narrow it to yours.
- **`pr2md queue`** shows what you still have to review, oldest first.
- **`pr2md show web 42`** prints one pull request: reviewers, builds, tasks and description, and whether each
  build ran on the latest commit.
- **`pr2md comments web 42 --unresolved`** prints only the threads that still need an answer.
- **Made for agents too.** One line in a project's instructions lets Claude Code answer "which of my PRs still
  need approval?" from the Markdown, or from `--json`.

## Interesting parts

- **Read-only by design.** The one HTTP client refuses anything except GET before a request is made. No
  command can approve, comment, merge or change anything.
- **Careful with the token.** It's never sent to any host other than Bitbucket's API, even when a paging link
  points elsewhere, and it's removed from error messages. The setup asks for read scopes only.
- **Honest about limits.** Long lists stop after a few pages, and the output says when more exist. Rate limits
  are retried after the wait Bitbucket asks for.
- **No dependencies.** About 350 lines of plain Node 22, tested offline against sample API responses.

## What I learned

Leaving things out can be the main feature. Because pr2md can't write, it's easy to trust it with a work
account or hand it to an agent. The docs page has a prompt that lets your agent do the setup, and the code is open source under the MIT license.
