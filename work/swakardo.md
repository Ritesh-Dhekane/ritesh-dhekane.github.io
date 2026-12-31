# Swakardo

> A digital business card, one QR scan to call, WhatsApp or save the contact.

- Built by: [Ritesh Dhekane](https://ritesh-dhekane.github.io/)
- Status: Live
- Role: Solo developer
- Built with: React, TypeScript, Vite, MUI, Cloudflare Workers, Hono, D1, R2, Vitest
- Type: SaaS, Web apps

- [Project page](https://ritesh-dhekane.github.io/work/swakardo)
- [Live site](https://swakardo.pages.dev/)
- [Demo](https://swakardo.pages.dev/demo)

Problem: A printed business card can't be tapped; the person holding it still has to type the number, find the WhatsApp chat and save the contact by hand.

## The problem

A printed business card can't be tapped. Whoever holds it still has to type the number, find the WhatsApp
chat and save the contact by hand. Swakardo puts all of that behind one scan.

## What I built

Swakardo is a digital business card and business page. Scan the QR on a printed card and a fast mobile
profile opens, with buttons to call, message on WhatsApp, email, open the map, follow social links and save
the contact as a vCard. It started as the card viewer inside my RD Platforms monorepo and became its own
product with a name, a repo and a live site at swakardo.pages.dev.

It has three parts: the public card page, a customer portal where owners build and manage their cards with
a live preview and upload their own images, and a separate admin portal. There are 134 card designs,
including 112 original themes in 11 groups, with six card layouts and owner customising for colours, font,
motion and background.

## How it works

- **Cloudflare, end to end.** The front ends run on Cloudflare Pages. The API is a Cloudflare Worker built
  with Hono, with D1 for data and R2 for images. The stack is built to stay on free tiers.
- **Sign in with Google, then its own sessions.** The API issues random session tokens and stores only
  their SHA-256 hash.
- **Privacy by design.** Views, clicks and saves are counted without storing any IP address or user agent.
- **A card page made for sharing.** The page is rendered on the server so it opens fast and WhatsApp and
  search engines get each card's title, description and preview image.
- **Monorepo.** The public app, the API and a shared package (card types, vCard, QR, WhatsApp link) live
  together, and typecheck, lint, format check, tests and build run before every pull request.

## Interesting parts

- **Cost guard.** R2 is the only part that could ever bill, so the Worker enforces every upload limit on
  the server: images only, checked by content and not just the header, 300 KB each, a per-user cap on
  stored images and uploads per day, and a ceiling on total storage below R2's free tier.
- **Plans from day one.** Users carry a plan, features are checked on the server, and admins can switch
  features per plan, so paid tiers can be turned on later without a rebuild. Payments are built around UPI
  with manual approval and are switched off until a UPI ID is set.
- **Admin with an audit trail.** Admins are checked by email on the server, can list users and cards and
  suspend a card, and every admin call is written to an audit log.
- **Schema changes as migrations.** The database changes only through numbered D1 migration files, which a
  GitHub Action applies before the Worker is deployed.
- **Learn it in the app.** A `/demo` tour walks a new customer or admin through the screens.

## What I learned

Building for a free-tier ceiling shapes everything: limits belong on the server, billing risk is a design
constraint, and a shared card is only as good as its link preview. Swakardo is live and still growing; the
repo is private, so there is no code link, but the site is open for anyone to try.
