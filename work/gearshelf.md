# GearShelf

> A storefront for creators who share affiliate links — a page per product, every link tagged by where it was shared, every click counted.

- Built by: [Ritesh Dhekane](https://ritesh-dhekane.github.io/)
- Status: In progress
- Role: Solo developer
- Built with: Astro, TypeScript, Cloudflare Workers, D1, R2, Docker, GitHub Pages
- Type: SaaS, Open source

- [Project page](https://ritesh-dhekane.github.io/work/gearshelf)
- [Live site](https://gearshelf.github.io/www/)
- [Source code](https://github.com/Gearshelf/starter)

Problem: Creators paste the same affiliate links under every reel and video, but can't tell which post actually sent the buyers.

**In progress: the demo store and the open-source starter are live; the hosted version isn't launched yet.**

## The problem

Creators paste the same affiliate links under every reel and video, but can't tell which post actually sent the buyers.

## What I built

- **Try it:** five demo stores for made-up creators (tech, gaming, home, fitness, fashion), each with its own look and layout, all built from the same open-source starter with only a settings file changed.
- **Open-source starter (MIT):** a static store with products as JSON in the repo, a GitHub Pages deploy for forks, optional privacy-friendly analytics, and an assistant skill to manage the store.
- **Full platform (private, in development):** multi-tenant stores on Cloudflare Workers with D1 and R2, with sub-domains, custom domains and sign-up.
- **Tracking that creators can use:** buy buttons go through tracked redirects to Amazon and Flipkart; each reel gets its own source tag and a short link with a QR code; Android links open straight in the shopping app.
- **Admin and analytics:** products, categories, kits, images, share links and themes; views and clicks by day, source, product, merchant and in-app browser.
- **Housekeeping:** a nightly dead-link checker and end-to-end tests that keep each store's data separate.
