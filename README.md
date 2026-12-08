# NTC Bus Seat Reservation System

A full-stack bus seat reservation system developed as an academic project, based on the inter-provincial bus transport operations of Sri Lanka's National Transport Commission (NTC).

The project explores how a microservices-based architecture can support bus route management, scheduling, user authentication, and seat reservations.

## Project Overview

The system separates key business functions into independent backend services and provides a web-based client for interacting with them.

Its main objective is to demonstrate the design and implementation of RESTful APIs for a transport reservation platform.

## Key Features

- **Authentication and authorization:** User authentication and role-based access control.
- **Route and bus management:** Management of transport routes and associated bus information.
- **Schedule management:** Creation and management of bus schedules.
- **Seat reservations:** Booking functionality connected to scheduled services.
- **Web interface:** A React-based client for interacting with the system.

## System Architecture

The repository is organized into four main components:

| Component | Responsibility |
|---|---|
| `auth-service` | Authentication and authorization |
| `schedule-management-service` | Route, bus, and schedule operations |
| `booking-service` | Seat reservation operations |
| `api-exhibit-client` | Frontend web application |

## Technology Stack

| Layer | Technologies |
|---|---|
| Frontend | React, TypeScript |
| Backend | Node.js, Express.js |
| Database | MySQL, Sequelize |
| Authentication | JWT, role-based access control |
| Deployment | DigitalOcean, Nginx, PM2 |

## Technical Highlights

- Designed RESTful APIs around separate business responsibilities.
- Implemented authentication and authorization for different user roles.
- Developed scheduling functionality involving recurring schedules and conflict handling.
- Integrated frontend and backend functionality.
- Worked with cloud deployment and application configuration.

## Running the Project Locally

### Prerequisites

- Node.js 18 or later (CI runs on Node 22)
- A MySQL database. The services use Sequelize models but do not create tables on startup, so the schema needs to exist before the first run.
- For bookings: an AWS account with an SQS queue. The booking service queues seat reservations through SQS.

### 1. Configure each service

Every service reads its settings from a `.env` file. Copy the template and fill in your values:

```bash
cp auth-service/.env.example auth-service/.env
cp schedule-management-service/.env.example schedule-management-service/.env
cp booking-service/.env.example booking-service/.env
```

All three services must share the same `JWT_SECRET`, because tokens issued by `auth-service` are verified by the other two.

### 2. Install and start the services

Run each service in its own terminal:

```bash
cd auth-service && npm install && npm run dev
cd schedule-management-service && npm install && npm run dev
cd booking-service && npm install && npm run dev
```

### 3. Start the web client

```bash
cd api-exhibit-client && npm install && npm run dev
```

The client is an API explorer that sends requests to the deployed endpoints and shows the responses for each user role (commuter, bus operator, NTC admin).

## Tests

The role-based access control middleware is covered by unit tests in the schedule and booking services. They check missing, invalid and expired tokens, trusted service-to-service calls, and permission checks per resource and HTTP method.

```bash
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
