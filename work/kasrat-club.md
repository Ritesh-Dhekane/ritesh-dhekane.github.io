# Kasrat Club

> Gym website, member login and a system for registrations, payments and renewals. Demo for an invented gym.

- Built by: [Ritesh Dhekane](https://ritesh-dhekane.github.io/)
- Status: Demo
- Role: Solo developer
- Built with: React, TypeScript, Vite, CSS
- Type: ERP & admin, Websites

- [Project page](https://ritesh-dhekane.github.io/work/kasrat-club)
- [Live site](https://ritesh-dhekane.github.io/kasrat-club/)
- [Demo](https://ritesh-dhekane.github.io/kasrat-club/#/erp)

Problem: Small gyms run on a register and WhatsApp, so renewals are missed, dues are forgotten and nobody knows who stopped coming.

## The problem

A small gym usually runs on a paper register, a UPI app and WhatsApp. Renewals slip by, part payments are
forgotten, and the owner finds out a member has left only when they have been gone for a month.

## What I built

- **Website:** training, plans and prices, class timings, a BMI and calorie calculator and a free trial form.
- **Member login:** days left, receipts, attendance streak, booked sessions and today's workout. Members also
  get a link to [LifeLogs](https://ritesh-dhekane.github.io/lifelogs-web/), a free tracker that stays on their phone.
- **Gym system:** registrations, part payments and receipts, renewals, freezes, check-in, enquiries, personal
  training sessions, expenses and reports.
- **Separate logins:** the owner sees the money, the front desk runs the day, and trainers see only their members.

## Interesting parts

- **Renewals add up correctly.** An early renewal starts after the old end date, a late one starts today, and
  month ends are handled.
- **One code base, many gyms.** Name, colours, layout and text come from a brand file, so a new gym gets its own
  look without a copy of the code.

## Good to know

This is a demo. The gym, its members and its prices are invented, the data stays in your browser, and no payment
or message is sent.
