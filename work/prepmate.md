# PrepMate AI

> AI mock interviews — hear the questions, type your answers, get honest feedback.

- Built by: [Ritesh Dhekane](https://ritesh-dhekane.github.io/)
- Status: Complete
- Role: Solo developer
- Built with: Python, Flask, JavaScript, Google Gemini, edge-tts, pytest
- Type: AI, Web apps

- [Project page](https://ritesh-dhekane.github.io/work/prepmate)

Problem: Students and junior developers rarely get to practise interviews and get specific feedback on their answers.

## The problem

Practising interviews alone is hard: you don't know what a good answer looks like, and friends don't give detailed feedback. "Prepare. Practice. Perform." was the idea.

## What I built

- Pick a role and hear **5 interview questions**, with each spoken word highlighted as it's read.
- Type your answers.
- Get **AI feedback** and a score per question, plus an overall score; the expected topics are shown only after you answer.
- Motion that makes it feel alive: speaking waveform, word glow, an "analysing" sequence and a score reveal — with reduced-motion support.

## How it works

- Flask serves the pages and one `/api/analyze` endpoint that calls Gemini server-side with **structured JSON output** and strict validation.
- 40 questions (10 per role) in JSON; the interview state lives in the browser — no database, no accounts.
- Question audio generated once with a text-to-speech library, with word timings for the highlight.
- pytest for the backend and question data, plus headless-browser checks for the UI.

## What I learned

Small, strict AI outputs (scores and short fields, validated) are far more reliable than asking a model for free text.
