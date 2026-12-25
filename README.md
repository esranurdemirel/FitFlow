<div align="center">

# 💪 FitFlow

### Workout Planner & Interval Timer

**Plan your workouts. Track your progress. Stay consistent.**

A dark-themed, offline-first Flutter workout application with a separately deployable FastAPI backend and a complete deployment and monitoring pipeline.

<br/>

![Flutter](https://img.shields.io/badge/Flutter-3.41.7-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.11-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Python](https://img.shields.io/badge/Python-3.12-3776AB?style=for-the-badge&logo=python&logoColor=white)
![FastAPI](https://img.shields.io/badge/FastAPI-Backend-009688?style=for-the-badge&logo=fastapi&logoColor=white)

![Docker](https://img.shields.io/badge/Docker-Containerization-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![GitHub Actions](https://img.shields.io/badge/GitHub_Actions-CI-2088FF?style=for-the-badge&logo=githubactions&logoColor=white)
![Prometheus](https://img.shields.io/badge/Prometheus-Monitoring-E6522C?style=for-the-badge&logo=prometheus&logoColor=white)
![Grafana](https://img.shields.io/badge/Grafana-Observability-F46800?style=for-the-badge&logo=grafana&logoColor=white)

<br/>

[Features](#-features) •
[Architecture](#-system-architecture) •
[Technologies](#-technology-stack) •
[Installation](#-getting-started) •
[API](#-backend-api) •
[Monitoring](#-monitoring--observability)

</div>

---

## 📌 Table of Contents

- [Overview](#-overview)
- [Features](#-features)
- [Application Screens](#-application-screens)
- [System Architecture](#-system-architecture)
- [Technology Stack](#-technology-stack)
- [Getting Started](#-getting-started)
- [Backend API](#-backend-api)
- [Automated Testing](#-automated-testing)
- [CI/CD Pipeline](#-cicd-pipeline)
- [Monitoring & Observability](#-monitoring--observability)
- [Logging Management](#-logging-management)
- [Project Structure](#-project-structure)
- [Configuration & Security](#-configuration--security)
- [Future Improvements](#-future-improvements)
- [Author](#-author)

---

## 🌟 Overview

**FitFlow** is a Flutter-based workout planner and interval timer designed to make home workouts easier to organize and track.

Users can create personalized workout routines, assign individual exercise and rest durations, configure workout rounds, and follow their sessions through an interactive interval timer.

The mobile application follows an **offline-first approach**, storing workout definitions and completed workout history locally using SQLite. No internet connection or backend service is required for normal mobile application usage.

In addition to the mobile application, a separate FastAPI backend was developed as part of the Software Deployment and Maintenance project. This backend demonstrates how a software application can be tested, packaged, deployed, monitored, and maintained using modern development tools.

The deployment environment includes Docker, Docker Compose, GitHub Actions, Prometheus, Grafana, Grafana Loki, and Grafana Alloy.

### 🎯 Project Goals

- Build a practical and user-friendly workout planning application.
- Provide customizable exercise and rest intervals.
- Support offline workout management.
- Develop a RESTful backend service.
- Automate testing and container image building.
- Monitor API performance and request activity.
- Collect and analyze application logs.
- Demonstrate a reproducible deployment workflow.

---

## 🚀 Features

### 📱 Mobile Application

| Feature                | Description                                         |
| ---------------------- | --------------------------------------------------- |
| Workout Management     | Create and save personalized workout routines.      |
| Exercise Configuration | Add multiple exercises with individual durations.   |
| Custom Intervals       | Configure work and rest durations independently.    |
| Flexible Rounds        | Set between 1 and 30 rounds per workout.            |
| Interval Timer         | Run workouts with a circular countdown interface.   |
| Timer Controls         | Start, pause, skip, and navigate between exercises. |
| Workout History        | Review completed workout sessions.                  |
| Training Statistics    | Track total workout time.                           |
| Offline Support        | Access workout data without an internet connection. |
| Local Storage          | Persist workout data using SQLite.                  |

### ⚙️ Backend & Deployment

- RESTful API developed with FastAPI.
- SQLite database with configurable storage path.
- Automated API tests using Pytest.
- Docker-based backend containerization.
- Multi-service deployment using Docker Compose.
- Continuous Integration with GitHub Actions.
- Application metrics with Prometheus.
- Custom monitoring dashboards with Grafana.
- Centralized logging using Grafana Loki.
- Docker log collection with Grafana Alloy.

---

## 🖥️ Application Screens

The mobile application uses a dark navy visual theme with a clean and minimal interface.

<!-- Add your actual application screenshots here -->

<div align="center">

|   Home Screen    |  Workout Timer   | Workout History  |
| :--------------: | :--------------: | :--------------: |
| _Add screenshot_ | _Add screenshot_ | _Add screenshot_ |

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
