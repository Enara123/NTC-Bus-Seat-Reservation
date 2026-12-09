# NTC Bus Seat Reservation System

[![Node.js](https://img.shields.io/badge/Node.js-339933?logo=nodedotjs&logoColor=white)](https://nodejs.org)
[![Express](https://img.shields.io/badge/Express-000000?logo=express&logoColor=white)](https://expressjs.com)
[![React](https://img.shields.io/badge/React-61DAFB?logo=react&logoColor=black)](https://react.dev)
[![TypeScript](https://img.shields.io/badge/TypeScript-3178C6?logo=typescript&logoColor=white)](https://www.typescriptlang.org)
[![MySQL](https://img.shields.io/badge/MySQL-4479A1?logo=mysql&logoColor=white)](https://www.mysql.com)
[![Sequelize](https://img.shields.io/badge/Sequelize-52B0E7?logo=sequelize&logoColor=white)](https://sequelize.org)
[![JWT](https://img.shields.io/badge/JWT-000000?logo=jsonwebtokens&logoColor=white)](https://jwt.io)
[![AWS SQS](https://img.shields.io/badge/AWS%20SQS-FF4F8B?logo=amazonsqs&logoColor=white)](https://aws.amazon.com/sqs/)
[![DigitalOcean](https://img.shields.io/badge/DigitalOcean-0080FF?logo=digitalocean&logoColor=white)](https://www.digitalocean.com)
[![Nginx](https://img.shields.io/badge/Nginx-009639?logo=nginx&logoColor=white)](https://nginx.org)

A microservices backend for reserving seats on inter-provincial buses, modelled on the operations of Sri Lanka's National Transport Commission (NTC). It covers user accounts with role-based access, route and timetable management, and seat bookings that can't oversell a bus.

> **Status:** this project is no longer hosted. It ran on DigitalOcean behind Nginx while it was live, and it's presented here as a case study. You can still run it locally with the steps below.

## Architecture

![NTC Seat Booking APIs architecture](docs/architecture.png)

Requests come in through the domain to an API gateway, which routes them to one of three services. Each service owns its own data:

| Component | Responsibility |
|---|---|
| `auth-service` | Sign-up, login, JWT access and refresh tokens, and role permissions |
| `schedule-management-service` | Cities, routes, buses, recurring schedule templates and the trips generated from them |
| `booking-service` | Seat reservations. Requests are queued on AWS SQS and written to the database by a worker that checks seat capacity |
| `api-exhibit-client` | A React app for exploring the API as each role: NTC admin, bus operator and commuter |

## My Role

I designed and built the whole system as part of my Web API Development coursework, including:

- Splitting the domain into three services and designing their REST APIs
- Authentication with JWT access and refresh tokens, and role-based permissions enforced by middleware in each service
- Service-to-service calls, where the booking service uses a trusted service token to read schedules and buses
- Schedule templates that generate concrete trips for a date range, including bus replacement
- The SQS-based booking flow
- The React client, and deployment to DigitalOcean with Nginx and PM2

## Tech Stack

| Layer | Technologies |
|---|---|
| Frontend | React, TypeScript, Material UI, Vite |
| Backend | Node.js, Express.js |
| Database | MySQL, Sequelize |
| Authentication | JWT, bcrypt, role-based access control |
| Messaging | AWS SQS |
| Testing | Node.js test runner, GitHub Actions |
| Deployment (original) | DigitalOcean, Nginx (gateway and reverse proxy), PM2 |

## Running Locally

### Prerequisites

- Node.js 18 or later (CI runs on Node 22)
- MySQL 8 (or MariaDB). For local development all three services can share one database. In the original deployment each service had its own.
- For bookings: an AWS account with an SQS queue. The booking service queues seat reservations through SQS.

### 1. Create the database

`db/schema.sql` creates every table, and `db/seed.sql` adds three starter roles (NTC admin, commuter, bus operator) and their permissions.

```bash
mysql -u root -p -e "CREATE DATABASE ntc_bus"
mysql -u root -p ntc_bus < db/schema.sql
mysql -u root -p ntc_bus < db/seed.sql
```

New users who sign up through `POST /auth/register` get the commuter role.

### 2. Configure each service

Every service reads its settings from a `.env` file. Copy the template and fill in your values:

```bash
cp auth-service/.env.example auth-service/.env
cp schedule-management-service/.env.example schedule-management-service/.env
cp booking-service/.env.example booking-service/.env
```

All three services must share the same `JWT_SECRET`, because tokens issued by `auth-service` are verified by the other two.

### 3. Install and start the services

Run each service in its own terminal:

```bash
cd auth-service && npm install && npm run dev
cd schedule-management-service && npm install && npm run dev
cd booking-service && npm install && npm run dev
```

### 4. Start the web client

```bash
cd api-exhibit-client && npm install && npm run dev
```

The client is an API explorer that shows the responses for each user role (commuter, bus operator, NTC admin). It still points at the original hosted URL, so it won't get responses until that URL is replaced with your local API address.

## Tests

Unit tests cover password hashing in the auth service and the role-based access control middleware in the schedule and booking services. The middleware tests check missing, invalid and expired tokens, trusted service-to-service calls, and permission checks per resource and HTTP method.

```bash
cd auth-service && npm test
cd booking-service && npm test
cd schedule-management-service && npm test
```

Tests run on every push and pull request through GitHub Actions.

## Project Context

Developed as part of the Web API Development coursework for the BSc (Hons) Computing degree.

This is an academic implementation and is not presented as an official NTC production system.

## Author

**Enara Koperahewa**

[Portfolio](https://enarakop.dev)
