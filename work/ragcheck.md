# ragcheck

> Scores the search half of a RAG app from the command line, including whether it refuses when it should.

- Built by: [Ritesh Dhekane](https://ritesh-dhekane.github.io/)
- Status: Open source
- Role: Solo developer
- Built with: Python
- Type: AI, Open source

- [Project page](https://ritesh-dhekane.github.io/work/ragcheck)
- [Source code](https://github.com/Ritesh-Dhekane/ragcheck)

Problem: It is hard to tell whether a change to a question-answering app made it better or worse.

## The problem

A small change to a question-answering app can fix three questions and break four others. Without a score, nobody notices.

## What I built

- **Any app:** it asks through a command or a web address, or scores answers saved earlier.
- **Useful numbers:** right source first, right source in the top few, correct and wrong refusals, and response time.
- **Compare two runs:** the change in each number, and the questions that got better or worse.
- **Limits for CI:** the run fails when a number drops too low.

## Interesting parts

- **Honest ranges.** Each rate comes with a 95% range, so a lucky run on 20 questions does not look like progress.
- **Errors are not refusals.** A crash is never counted as a correct "not found".

## Good to know

It checks which source was found, not the wording of the answer. It uses no AI model and has no dependencies.
