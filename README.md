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

Local installation and configuration instructions will be added after verifying the requirements and startup commands for each service.

## Project Context

Developed as part of the Web API Development coursework for the BSc (Hons) Computing degree.

This is an academic implementation and is not presented as an official NTC production system.

## Author

**Enara Koperahewa**

[Portfolio](https://enarakop.dev)
