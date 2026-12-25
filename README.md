<div align="center">

# FitFlow

### Offline-First Workout Planner & Interval Timer

A Flutter-based workout application with a separately deployed FastAPI backend, automated testing, containerization, monitoring, and centralized logging.

[![Flutter](https://img.shields.io/badge/Flutter-Mobile-blue?logo=flutter)](https://flutter.dev/)
[![Python](https://img.shields.io/badge/Python-3.12-blue?logo=python)](https://www.python.org/)
[![FastAPI](https://img.shields.io/badge/FastAPI-Backend-009688?logo=fastapi)](https://fastapi.tiangolo.com/)
[![Docker](https://img.shields.io/badge/Docker-Deployment-2496ED?logo=docker)](https://www.docker.com/)
[![GitHub Actions](https://img.shields.io/badge/GitHub%20Actions-CI-2088FF?logo=githubactions)](https://github.com/features/actions)

</div>

---

## 📌 Project Overview

FitFlow is an offline-first workout planner and interval timer developed with Flutter.

The application allows users to create workout routines, configure exercise and rest durations, manage workout rounds, and track their workout history.

As part of the Software Deployment and Maintenance assignment, a separate FastAPI backend was developed to demonstrate software packaging, automated testing, containerized deployment, monitoring, and centralized logging.

The mobile application operates independently using local SQLite storage. The backend is a separate component developed for the deployment assignment.

## ✨ Features

### Mobile Application

- Create and manage workout routines.
- Configure exercise and rest durations.
- Set the number of exercises and workout rounds.
- Start, pause, skip, and navigate between intervals.
- Track completed workouts.
- View workout history and total training time.
- Store workout data locally using SQLite.
- Use the application offline.
- Dark navy user interface.

### Backend & Deployment

- REST API developed with FastAPI.
- SQLite database for backend data storage.
- Docker-based containerization.
- Multi-service deployment using Docker Compose.
- Automated testing with Pytest.
- Continuous Integration with GitHub Actions.
- Application metrics with Prometheus.
- Monitoring dashboards with Grafana.
- Centralized logging using Grafana Loki.
- Docker log collection with Grafana Alloy.

---

## 🖥️ Application Screens

The mobile application uses a dark navy visual theme with a clean and minimal interface.

<!-- Add your actual application screenshots here -->

<div align="center">

|  Home Screen   | Workout Timer  | Workout History |
| :------------: | :------------: | :-------------: |
| Add screenshot | Add screenshot | Add screenshot  |

</div>

---

## 🏗️ System Architecture

FitFlow consists of two separate components:

1. **Flutter Mobile Application:** An offline-first application that stores workout data locally using SQLite.
2. **FastAPI Backend:** A separately deployed REST API used to demonstrate deployment, testing, monitoring, and logging.

The mobile application does not depend on the backend for normal operation.

### Deployment Architecture

```mermaid
flowchart TB
    subgraph MOBILE["Mobile Application"]
        A[Flutter App]
        B[(Local SQLite)]
        A <--> B
    end

    subgraph BACKEND["Docker Deployment"]
        C[FastAPI]
        D[(SQLite Database)]
        C <--> D

        C --> E[Prometheus Metrics]
        E --> F[Prometheus]
        F --> G[Grafana Dashboard]

        C --> H[Docker Logs]
        H --> I[Grafana Alloy]
        I --> J[Grafana Loki]
        J --> K[Grafana Explore]
    end

    subgraph CI["Continuous Integration"]
        L[GitHub Repository]
        M[GitHub Actions]
        N[Automated Tests]
        O[Docker Image Build]
        L --> M
        M --> N
        N --> O
    end
```

### Logging Pipeline

FitFlow uses Grafana Alloy and Loki to collect and explore backend logs.

```text
FastAPI JSON Logs
       |
       v
Docker Container Logs
       |
       v
Grafana Alloy
       |
       v
Grafana Loki
       |
       v
Grafana Explore
```

The backend generates structured JSON logs for workout and history operations. Grafana Alloy collects logs from the API container and forwards them to Loki.

Logs can be explored in Grafana using:

```logql
{service="fitflow-api"}
```

---

## 🛠️ Technology Stack

| Component            | Technology      |
| -------------------- | --------------- |
| Mobile Application   | Flutter, Dart   |
| Local Storage        | SQLite          |
| Backend API          | Python, FastAPI |
| Backend Database     | SQLite          |
| Containerization     | Docker          |
| Service Management   | Docker Compose  |
| Automated Testing    | Pytest          |
| CI Pipeline          | GitHub Actions  |
| Metrics Collection   | Prometheus      |
| Monitoring Dashboard | Grafana         |
| Log Collection       | Grafana Alloy   |
| Log Storage          | Grafana Loki    |

---

## 🚀 Getting Started

### Prerequisites

- Docker and Docker Compose
- Python 3.12 (for local backend development)
- Flutter SDK (for mobile application development)
- Git

### Clone the Repository

```bash
git clone https://github.com/esranurdemirel/FitFlow.git
cd FitFlow
```

### Configure Environment Variables

Create a local environment file:

```bash
cp .env.example .env
```

Update the values if necessary.

### Start the Deployment

Build and start all services:

```bash
docker compose up -d --build
```

Check running containers:

```bash
docker compose ps
```

---

## 🔌 Backend API

The FastAPI backend provides the following endpoints:

| Method | Endpoint    | Description                |
| ------ | ----------- | -------------------------- |
| GET    | `/health`   | Checks API health          |
| GET    | `/workouts` | Lists workouts             |
| POST   | `/workouts` | Creates a workout          |
| POST   | `/history`  | Saves workout history      |
| GET    | `/metrics`  | Exposes Prometheus metrics |

The interactive API documentation is available at:

```text
http://localhost:8000/docs
```

---

## 🐳 Docker Deployment

The application infrastructure is managed with Docker Compose.

The deployment includes five services:

- **API:** Runs the FastAPI backend.
- **Prometheus:** Collects application metrics.
- **Grafana:** Displays monitoring dashboards.
- **Loki:** Stores application logs.
- **Alloy:** Collects Docker container logs and forwards them to Loki.

### Start Services

```bash
docker compose up -d --build
```

### Check Services

```bash
docker compose ps
```

### View Logs

```bash
docker compose logs -f api
```

### Stop Services

```bash
docker compose down
```

### Stop Services and Remove Named Volumes

```bash
docker compose down -v
```

The backend database is stored in `./backend/data`, so it remains outside the container lifecycle.

---

## 🧪 Automated Testing

Backend tests are implemented using Pytest.

To run the tests locally:

```bash
cd backend
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt
python -m pytest
```

The test suite contains five tests covering API health, workout operations, and history operations.

---

## ⚙️ GitHub Actions

GitHub Actions provides an automated Continuous Integration (CI) pipeline.

The workflow performs the following steps:

1. Checks out the repository.
2. Sets up Python 3.12.
3. Installs backend dependencies.
4. Runs automated tests.
5. Builds the Docker image.

The workflow runs automatically when changes are pushed to the repository.

---

## 📊 Monitoring

Prometheus collects backend metrics, while Grafana provides dashboards for monitoring API activity.

The Grafana dashboard includes four panels:

- **Total Workout Requests**
- **Failed HTTP Requests**
- **HTTP Requests by Status**
- **Average Response Time**

### Monitoring Services

| Service    | URL                   |
| ---------- | --------------------- |
| FastAPI    | http://localhost:8000 |
| Prometheus | http://localhost:9090 |
| Grafana    | http://localhost:3000 |

---

## 📝 Log Monitoring

Grafana Loki stores backend logs collected by Grafana Alloy.

The logs include successful operations and validation warnings. They can be inspected through Grafana Explore using the following query:

```logql
{service="fitflow-api"}
```

This provides a centralized view of the backend container logs.

---

## 📁 Project Structure

```text
FitFlow/
├── .github/
│   └── workflows/
│       └── ci.yml
├── backend/
│   ├── data/
│   ├── tests/
│   ├── main.py
│   ├── requirements.txt
│   └── Dockerfile
├── lib/
│   └── main.dart
├── monitoring/
│   ├── prometheus.yml
│   └── config.alloy
├── docker-compose.yml
├── .dockerignore
├── .env.example
└── README.md
```

---

## 🔒 Security

- Environment-specific configuration is kept outside the source code.
- `.env` files are excluded from Git using `.gitignore`.
- `.dockerignore` prevents unnecessary files from being included in the Docker build context.
- The backend database is stored using a persistent host directory.

---

## 🔮 Future Improvements

- Add user authentication and authorization.
- Introduce additional API integration tests.
- Add automated dashboard provisioning.
- Implement automated deployment to a cloud environment.
- Expand monitoring with additional performance metrics.

---

## 👩‍💻 Author

**Esranur Demirel**

GitHub: [@esranurdemirel](https://github.com/esranurdemirel)
