# TestFlare

> Internal Android build distribution for teams — upload a build, testers install it from a store-style page with a QR.

- Built by: [Ritesh Dhekane](https://ritesh-dhekane.github.io/)
- Status: In progress
- Role: Solo developer
- Built with: React, TypeScript, Vite, Cloudflare Workers, Hono, D1, R2, KV, Turnstile
- Type: SaaS, Open source

- [Project page](https://ritesh-dhekane.github.io/work/testflare)
- [Demo](https://ritesh-dhekane.github.io/media/demos/testflare.mp4)
- [Source code](https://github.com/Ritesh-Dhekane/testflare)

Problem: Microsoft App Center shut down in 2025, leaving teams without a simple way to get test builds onto testers' phones.

**In progress: open source (MIT), not launched yet.**

## The problem

Microsoft App Center shut down in 2025, leaving teams without a simple way to get test builds onto testers' phones.

## What I built

- **For teams:** a company signs up, adds its apps and uploads builds from the browser, a build pipeline or the command line.
- **For testers:** a store-style page with the version, size and "What's new", and a QR code to install it. Apps can be public or open only to invited testers.
- **Channels:** separate Dev, QA and Release builds of the same app.
- **Safety:** email checks, a bot check at sign-in, and access tokens that expire.
- Grew out of Internal Playstore, rebuilt from scratch for many companies. Builds are kept in Cloudflare R2, so downloads have no transfer fees.
