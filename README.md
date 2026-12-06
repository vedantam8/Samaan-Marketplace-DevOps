# Samaan Marketplace – DevOps Project

A manufacturer-to-customer marketplace project deployed using Docker and Kubernetes on AWS EC2.

## Technology Stack

- Frontend: HTML, CSS, JavaScript, Nginx
- Backend: Python, FastAPI, SQLAlchemy
- Database: PostgreSQL
- Security: JWT utilities, Argon2 password hashing
- Containers: Docker
- Orchestration: K3s Kubernetes
- Cloud: AWS EC2, Ubuntu

## Architecture

Buyer → Nginx Frontend → FastAPI Backend → SQLAlchemy → PostgreSQL

The frontend and backend run as Docker containers deployed on a single-node K3s cluster. PostgreSQL runs separately and is accessed over the private AWS network.

## Repository Structure

- `backend/` – FastAPI application, database models and configuration
- `frontend/` – HTML, CSS, JavaScript and Nginx configuration
- `kubernetes/` – Kubernetes deployment manifests
- `docs/` – Project documentation

## Implemented API Endpoints

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/` | Welcome endpoint |
| GET | `/health` | Application health |
| GET | `/health/database` | Database connectivity |
| POST | `/auth/register` | Buyer registration |

The database contains 13 SQLAlchemy models covering users, manufacturers, products, inventory, carts, orders, payments and addresses. Not all these models currently have corresponding API workflows.

## Kubernetes Access

| Component | NodePort |
|---|---:|
| Frontend | 30081 |
| Backend | 30080 |

## Security Practices

- Environment files and secrets are excluded from Git.
- Database credentials are supplied through environment variables.
- Kubernetes uses a Secret reference for backend configuration.
- Passwords are hashed before storage.

## Future Improvements

- Complete buyer authentication
- Manufacturer and product APIs
- Cart, checkout and order workflows
- Payment integration
- HTTPS and domain configuration
- CI/CD pipeline
- Monitoring, backups and high availability

## Project Status

This is a demonstration and learning deployment, not a production-ready high-availability system.
