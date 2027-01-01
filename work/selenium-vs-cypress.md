# Selenium vs Cypress under network latency

> An MCA research project measuring how two test frameworks behave when the network is slow.

- Built by: [Ritesh Dhekane](https://ritesh-dhekane.github.io/)
- Status: Live
- Role: Researcher and developer
- Built with: Selenium, Cypress, Node.js, JavaScript, Google Apps Script
- Type: Research, Tools

- [Project page](https://ritesh-dhekane.github.io/work/selenium-vs-cypress)
- [Live site](https://ritesh-dhekane.github.io/selenium-vs-cypress-latency/)
- [Source code](https://github.com/Ritesh-Dhekane/selenium-vs-cypress-latency)

Problem: Teams pick a UI testing framework without data on how it copes with slow, real-world networks.

## The problem

Teams pick a UI testing framework without data on how it copes with slow, real-world networks.

## What I built

- A local copy of a real app (2AM Notes Pro running its real Apps Script code) with the **same server-side delay** applied to every test suite.
- Four suites plus Cypress retry variants; 300 real runs with the results published as a small website.
- No invented numbers: every chart comes from the recorded runs.
