# VendorFlow

> One backend to manage products, stock and listings across Amazon, Flipkart and other marketplaces.

- Built by: [Ritesh Dhekane](https://ritesh-dhekane.github.io/)
- Status: In progress
- Role: Solo developer
- Built with: Java 21, Spring Boot 3.5, Amazon Selling Partner API, OpenAPI, Maven
- Type: SaaS, Web apps

- [Project page](https://ritesh-dhekane.github.io/work/vendorflow)
- [Demo](https://ritesh-dhekane.github.io/media/demos/vendorflow.mp4)

Problem: Sellers on several marketplaces update the same product and stock in every seller dashboard by hand.

## The problem

Sellers on several marketplaces update the same product and stock in every seller dashboard by hand.

## What I built

- Products, inventory and marketplace connections managed in one API, with a publish workflow that routes each product to the right marketplace integration.
- **Real Amazon Selling Partner API integration:** reads live catalog items and the seller's own listings, and updates listing fields — no simulated responses.
- Modular monolith with architecture decision records; single-client MVP designed so multi-tenancy can be added later.
- OpenAPI docs and one error format across every endpoint.
