# askdocs

> Ask your PDFs a question and get the exact passage and page, or a clear "not found". Runs locally.

- Built by: [Ritesh Dhekane](https://ritesh-dhekane.github.io/)
- Status: Open source
- Role: Solo developer
- Built with: Python, SQLite, ONNX, MCP
- Type: AI, Open source

- [Project page](https://ritesh-dhekane.github.io/work/askdocs)
- [Source code](https://github.com/Ritesh-Dhekane/askdocs)

Problem: Chat tools answer from your documents with confidence, even when the answer is not there.

## The problem

Finding one line in a long lease or handbook is slow, and a chatbot may invent the answer.

## What I built

- **Quotes, not guesses:** up to three passages, each with its file and page.
- **Search by meaning:** an optional small model, so "vacation days" can find "annual leave".
- **Three ways in:** command line, a local web page and a read-only MCP server.

## How well it works

On 60 questions about three sample documents, adding meaning moved the right page to first place from 23 to 32 of the 43
answerable questions. It still refused 16 of the 17 questions the documents do not answer.

## Good to know

The documents and questions are small and written by me, so treat the numbers as a rough guide. No account or API key is needed.
