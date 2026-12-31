# Clickpool

> One shared photo gallery for an event — guests scan a QR and drop their photos into the host's own Google Drive.

- Built by: [Ritesh Dhekane](https://ritesh-dhekane.github.io/)
- Status: In progress
- Role: Solo developer
- Built with: React, TypeScript, Vite, PWA, Cloudflare Workers, Hono, D1, Google Drive API
- Type: Web apps

- [Project page](https://ritesh-dhekane.github.io/work/clickpool)
- [Live site](https://ritesh-dhekane.github.io/clickpool/)

Problem: After a wedding, trip or college fest, everyone's photos stay scattered across phones and chat groups, and nobody ends up with the full set.

## The problem

After a wedding, a trip or a college fest, everyone's photos stay on their own phones. They get shared in
pieces across chat groups, compressed along the way, and nobody ends up with the full set. Shared-album apps
fix that, but they want an account from every guest and charge for the storage.

## What I built

Clickpool is one shared gallery per event. The host signs in with Google and creates the event; guests scan
a QR code or open an invite link, join with a name, and upload straight from their phones. Everything lands
in a folder in the **host's own Google Drive**, so there is no storage bill and the host keeps the originals.

The gallery reads like a feed: thumbnails, sub-albums, a timeline built from each photo's EXIF time, a
slideshow, likes and highlights, and downloads of single photos or the whole album.

## How it works

- **React front end on GitHub Pages, API on a Cloudflare Worker.** The API is built with Hono and keeps
  events, guests and photo records in D1, with numbered migrations.
- **Least access to Google.** The app asks only for the `drive.file` scope, so it can see the files it
  created and nothing else in the host's Drive. The host's refresh token is encrypted at rest (AES-GCM).
- **Uploads skip the server.** The Worker opens a resumable Drive upload session with the host's token and
  hands the URL to the guest's phone, which uploads the photo directly to Drive. Large files and patchy
  mobile networks survive, and the Worker never carries the bytes.
- **Tested against real migrations.** Route tests run on a SQLite test database built from the same
  migrations, alongside tests for the upload, queue, zip and slideshow logic.

## Interesting parts

- **The host stays in control.** Guests can be approved, given roles or revoked; photos can be moderated;
  uploads open and close with an event window. If the host disconnects Google, the event turns read-only and
  the files simply stay in their Drive.
- **Duplicates kept once.** Each upload is hashed, so the same photo sent twice is stored once.
- **"My photos" without a face database.** On-device face matching finds a guest's own pictures. The face
  fingerprint stays in the guest's browser for that event, never reaches the server, and "Forget me" erases
  it.
- **Downloads in the browser.** The whole album is zipped on the guest's device in parts, so downloads
  never pass through the server.

## What I learned

Letting the user's own storage do the heavy lifting changes the whole design: costs drop to almost nothing,
privacy gets simpler, and the server's job shrinks to handing out permissions. The app is built and its
front end is live; the API goes live once its Cloudflare and Google setup is done. The source is private.
