# StudentFlow

> Online admissions — students apply step by step and upload documents; admins review and approve.

- Built by: [Ritesh Dhekane](https://ritesh-dhekane.github.io/)
- Status: Complete
- Role: Solo developer
- Built with: Java 17, Spring Boot 3, Spring Security, JWT, MySQL, Flyway, MinIO, React, MUI, Docker
- Type: Web apps

- [Project page](https://ritesh-dhekane.github.io/work/studentflow)
- [Demo](https://ritesh-dhekane.github.io/media/demos/studentflow.mp4)

Problem: College admissions still run on paper forms and photocopies of mark sheets.

## The problem

College admissions still run on paper forms and photocopies of mark sheets.

## What I built

- **Step-by-step application:** personal details → education → documents, with the server enforcing step order, ownership and validation.
- **Document upload** (mark sheets, certificates, photo, ID) to MinIO object storage, with type and size checks.
- Final submission locks the application; an **admin review panel** with role-based APIs approves or rejects it.
- Spring Boot + MySQL with Flyway migrations and JWT auth; React + MUI web portal; runs locally with Docker Compose.
