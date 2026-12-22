<div align="center">

# ☁️ CloudDeploy

**Automated CI/CD, Infrastructure Provisioning & Monitoring Platform**

*End-to-end DevOps automation for a FastAPI + PostgreSQL REST API — from code commit to testing, security scanning, containerization, AWS provisioning, Kubernetes deployment, observability, and recovery.*

[![Python](https://img.shields.io/badge/Python-3.12%2B-3776AB?style=for-the-badge&logo=python&logoColor=white)](https://www.python.org/)
[![FastAPI](https://img.shields.io/badge/FastAPI-009688?style=for-the-badge&logo=fastapi&logoColor=white)](https://fastapi.tiangolo.com/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)](https://www.postgresql.org/)
[![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?style=for-the-badge&logo=docker&logoColor=white)](https://www.docker.com/)
[![GitHub Actions](https://img.shields.io/badge/GitHub_Actions-CI%2FCD-2088FF?style=for-the-badge&logo=githubactions&logoColor=white)](https://github.com/features/actions)
[![Terraform](https://img.shields.io/badge/Terraform-AWS-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)](https://www.terraform.io/)
[![Ansible](https://img.shields.io/badge/Ansible-EE0000?style=for-the-badge&logo=ansible&logoColor=white)](https://www.ansible.com/)
[![Kubernetes](https://img.shields.io/badge/Kubernetes-Minikube-326CE5?style=for-the-badge&logo=kubernetes&logoColor=white)](https://kubernetes.io/)
[![Prometheus](https://img.shields.io/badge/Prometheus-E6522C?style=for-the-badge&logo=prometheus&logoColor=white)](https://prometheus.io/)
[![Grafana](https://img.shields.io/badge/Grafana-F46800?style=for-the-badge&logo=grafana&logoColor=white)](https://grafana.com/)
[![Trivy](https://img.shields.io/badge/Trivy-Security-1904DA?style=for-the-badge&logo=aquasecurity&logoColor=white)](https://trivy.dev/)
[![Nginx](https://img.shields.io/badge/Nginx-Proxy-009639?style=for-the-badge&logo=nginx&logoColor=white)](https://nginx.org/)

[Quick Start](#-quick-start) • [Architecture](#-system-architecture) • [API Reference](#-api-endpoints) • [Docs](#-documentation)

</div>

---

## 🎯 What This Project Covers

CloudDeploy simulates a real-world junior/mid-level DevOps platform in one clean monorepo:

- ✅ **Automated Quality Gates** — linting (`ruff`), API tests (`pytest`), IaC & K8s manifest validation
- 🔒 **Security First** — Trivy vulnerability/secret/IaC scans, non-root containers (UID `10001`), IMDSv2, encrypted volumes, restricted `/metrics`
- 🏗️ **Infrastructure as Code** — modular Terraform for AWS (VPC, EC2, IAM, immutable Amazon ECR) + Ansible server hardening
- ☸️ **Container Orchestration** — local Docker Compose stack and Minikube Kubernetes manifests with HPA & rolling updates
- 📊 **Observability & Recovery** — Prometheus metrics, alert rules, pre-provisioned Grafana dashboard, and automated PostgreSQL backups

---

## 🧭 System Architecture

### Interactive CI/CD & Delivery Pipeline

```mermaid
flowchart LR
    A["Developer\n(Git Push / PR)"] --> B["GitHub Repo"]
    B --> C["GitHub Actions\nLint • Test • Validate"]
    C --> D["Trivy\nVuln & Secret Scan"]
    D --> E["Docker Build\n& Amazon ECR"]
    E --> F["Kubernetes / Compose\nFastAPI + PostgreSQL"]
    G["Terraform + Ansible\nAWS VPC • EC2 • IAM"] --> F
    F --> H["Prometheus\nMetrics & Alerts"]
    H --> I["Grafana\nDashboards"]
```

### Runtime & Monitoring Flow

```mermaid
sequenceDiagram
    actor User
    participant Nginx as Nginx / Ingress
    participant API as FastAPI Backend
    participant DB as PostgreSQL 16
    participant Prom as Prometheus
    participant Graf as Grafana

    User->>Nginx: HTTP Request (/api/v1/items)
    Nginx->>API: Proxy Pass (Port 8000)
    API->>DB: Query / Mutate (Psycopg 3)
    DB-->>API: Rows / Result
    API-->>Nginx: JSON Response
    Nginx-->>User: Response + Security Headers
    loop Every 15s
        Prom->>API: GET /metrics (Internal Network)
        API-->>Prom: Latency, Error Rate, DB Up
    end
    Graf->>Prom: PromQL Queries
    Prom-->>Graf: Live Dashboards & Alert States
```

### Visual Overview Diagram

![CloudDeploy Architecture](docs/architecture.png)

---

## 🛠 Tech Stack

| Category | Tools | Role |
|---|---|---|
| **Backend & Database** | FastAPI, SQLAlchemy 2, Psycopg 3, PostgreSQL 16 | REST API, `/health` & `/ready` probes, metrics |
| **Reverse Proxy** | Nginx | Routing, security headers, internal-only `/metrics` |
| **Containerization** | Docker, Docker Compose | Multi-stage non-root image and local environment |
| **CI/CD & Security** | GitHub Actions, Trivy | Lint, tests, IaC checks, vulnerability scans, ECR push |
| **Cloud & IaC** | AWS, Terraform (modular) | VPC, subnet, SG, EC2 (IMDSv2 + gp3), IAM, immutable ECR |
| **Config Management** | Ansible | Docker installation, UFW firewall, `fail2ban` setup |
| **Orchestration** | Kubernetes (Minikube) | Deployments, Services, Ingress, ConfigMap/Secret, HPA |
| **Observability** | Prometheus, Grafana | Scrape configs, alert rules, auto-provisioned dashboard |
| **Automation** | Bash | Deploy, health-check, backup (retention), cleanup scripts |

---

## 🚀 Quick Start

### 1. Run Locally with Docker Compose (Fastest Path)

```bash
./scripts/deploy.sh compose
```

Starts PostgreSQL, FastAPI, Nginx, Prometheus, and Grafana, then runs automated health checks.

| Service | URL | Notes |
|---|---|---|
| **API (via Nginx)** | `http://localhost:8080` | Uses `8080` to avoid host port `80` conflicts |
| **Swagger UI Docs** | `http://localhost:8080/docs` | Interactive OpenAPI explorer |
| **Prometheus** | `http://localhost:9090` | Scrape targets & alert rules |
| **Grafana** | `http://localhost:3000` | Default login: `admin` / `admin` |

<details>
<summary><b>⚙️ Need custom host ports? (Click to expand)</b></summary>

```bash
NGINX_PORT=8081 PROMETHEUS_PORT=9091 GRAFANA_PORT=3001 ./scripts/deploy.sh compose
```

</details>

### 2. Run Backend Lint & Tests Locally

Supports **Python 3.12+** (including **Python 3.14 on macOS** via `psycopg[binary]`).

```bash
cd application/backend
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
hash -r                  # refresh shell cache so zsh picks up .venv tools
ruff check app tests
pytest -v
```

### 3. Deploy to Kubernetes (Minikube)

```bash
minikube start --cpus=2 --memory=4096
minikube addons enable ingress
minikube addons enable metrics-server
./scripts/deploy.sh minikube
```

Verify the service with port-forwarding:

```bash
kubectl port-forward -n clouddeploy svc/clouddeploy-backend 8080:80
curl http://127.0.0.1:8080/ready
```

---

## 📡 API Endpoints

| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/` | Service metadata & OpenAPI docs link |
| `GET` | `/health` | Liveness probe |
| `GET` | `/ready` | Readiness probe (checks PostgreSQL connectivity) |
| `GET` | `/metrics` | Prometheus metrics (internal network only behind Nginx) |
| `GET` | `/api/v1/items` | List items (supports `skip` & `limit`) |
| `POST` | `/api/v1/items` | Create a new item |
| `GET` | `/api/v1/items/{id}` | Retrieve a single item |
| `PUT` | `/api/v1/items/{id}` | Update an item |
| `DELETE` | `/api/v1/items/{id}` | Delete an item |

---

## 🧰 Operations Cheat Sheet

<details>
<summary><b>Click to view day-to-day helper commands</b></summary>

```bash
# Check API liveness & PostgreSQL readiness
./scripts/health-check.sh http://127.0.0.1:8080

# Create compressed PostgreSQL backup (keeps last 7 backups)
./scripts/backup.sh

# Tear down Docker Compose (append --volumes to wipe DB/metrics data)
./scripts/cleanup.sh compose

# Delete Minikube deployment namespace
./scripts/cleanup.sh minikube
```

</details>

---

## 📁 Project Structure

<details>
<summary><b>Click to expand full repository tree</b></summary>

```text
CloudDeploy/
├── application/
│   ├── backend/
│   │   ├── app/                # FastAPI routes, models, schemas, DB, config
│   │   ├── tests/              # Automated pytest suite (SQLite-isolated)
│   │   ├── pyproject.toml      # Ruff & pytest configuration
│   │   ├── requirements.txt    # Python 3.12+ / 3.14-ready dependencies
│   │   └── Dockerfile          # Multi-stage non-root build (UID 10001)
│   └── database/
│       └── init.sql            # PostgreSQL schema & initial seed rows
├── docker/
│   ├── docker-compose.yml      # Full local stack + observability
│   └── nginx/nginx.conf        # Reverse proxy & security headers
├── .github/workflows/
│   ├── ci.yml                  # Lint, test, Compose/TF/K8s checks
│   ├── security-scan.yml       # Trivy FS, IaC, secret & image scans
│   └── deploy.yml              # OIDC Amazon ECR push & K8s rollout
├── terraform/                  # Modular AWS VPC, EC2, IAM & ECR
├── ansible/                    # Ubuntu inventory template & playbook
├── kubernetes/                 # Namespace, ConfigMap/Secret, Deployments, Services, Ingress, HPA
├── monitoring/                 # Prometheus config, alerts & Grafana dashboard
├── scripts/                    # deploy.sh, health-check.sh, backup.sh, cleanup.sh
└── docs/                       # architecture.png & operational guides
```

</details>

---

## 📚 Documentation

| Guide | What You'll Find |
|---|---|
| **[Setup Guide](docs/setup-guide.md)** | Local Python, Docker Compose, and Minikube setup |
| **[Deployment Guide](docs/deployment-guide.md)** | GitHub Actions secrets, Terraform AWS provisioning, Ansible, rollback & backups |
| **[Troubleshooting Guide](docs/troubleshooting.md)** | Common fixes for Docker, Kubernetes, Prometheus, and Terraform |

---

<div align="center">

Built with ❤️ to demonstrate production-oriented DevOps practices.

</div>
