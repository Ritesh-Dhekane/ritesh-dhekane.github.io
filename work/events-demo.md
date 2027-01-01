# Sabha Events

> Event tickets with QR codes, waiting lists and check-in at the gate. Demo for an invented company.

- Built by: [Ritesh Dhekane](https://ritesh-dhekane.github.io/)
- Status: Demo
- Role: Solo developer
- Built with: React, TypeScript, Vite, CSS
- Type: Web apps, ERP & admin

- [Project page](https://ritesh-dhekane.github.io/work/events-demo)
- [Live site](https://ritesh-dhekane.github.io/events-demo/)
- [Demo](https://ritesh-dhekane.github.io/events-demo/#/signin)

Problem: Small events sell tickets in forms and chats, then check names off a printed list at the door.

## The problem

Tickets sold through forms and chats lead to double bookings, and the gate works from a printed list.

## What I built

- **Visitors:** find an event, pick a ticket, use a discount code, keep the QR ticket on the phone and save the date.
- **Organisers:** events, ticket types, attendees, waiting list, sponsors, tasks, income and expenses.
- **Gate:** scan or type the code, see when a ticket was already used, and undo with a reason.

## Interesting parts

- **No overselling.** Both the ticket type and the total seats are checked.
- **A waiting list that works.** When someone cancels, the first person waiting gets the seat.
- **A ticket works once.** A cancelled ticket can never be used again.

## Good to know

This is a demo with sample events. The data stays in your browser and no payment is taken. Camera scanning works only in
some browsers, so the gate can always type the code.
