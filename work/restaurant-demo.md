# Kokum Kitchen

> Restaurant site with QR table ordering, a kitchen screen and bills with GST. Demo, invented restaurant.

- Built by: [Ritesh Dhekane](https://ritesh-dhekane.github.io/)
- Status: Demo
- Role: Solo developer
- Built with: React, TypeScript, Vite, CSS
- Type: ERP & admin, Websites

- [Project page](https://ritesh-dhekane.github.io/work/restaurant-demo)
- [Live site](https://ritesh-dhekane.github.io/restaurant-demo/)
- [Demo](https://ritesh-dhekane.github.io/restaurant-demo/#/staff)

Problem: Orders on paper slips get lost between the table, the kitchen and the bill.

## The problem

A paper slip goes from the table to the kitchen to the counter, and dishes or changes get lost on the way.

## What I built

- **Customers:** menu, timings and table booking. A table link opens the menu for ordering, with order status, call waiter
  and ask for the bill.
- **Kitchen screen:** new orders, start, ready, and a switch for sold-out dishes.
- **Tables and bills:** move and join tables, takeaway, discounts, part cash and part UPI.
- **Owner side:** menu editor, printable QR cards, reports and day close.

## Interesting parts

- **Exact money.** Sums are kept in whole paise, so a bill split by people or by items always adds up.
- **Old bills stay correct.** Each item keeps the price it was ordered at, and tax is fixed when the bill is made.
- **Separate logins.** Only the owner sees cost prices and profit.

## Good to know

This is a demo with sample data. It stays in your browser, so the phone and the kitchen screen share orders only
between tabs of one browser. No money moves.
