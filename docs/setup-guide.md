# Setup Guide

## Prerequisites

- Docker Desktop or Docker Engine + Compose v2
- Python 3.12 (for local backend development and tests)
- Minikube + `kubectl` (for local Kubernetes deployment)
- Terraform >= 1.6 (for AWS provisioning)
- Ansible (for Ubuntu EC2 configuration)
- Trivy (optional, for local security scanning)

## 1. Local Backend & Tests

```bash
cd application/backend
python3 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
ruff check app tests
pytest -v
```

## 2. Full Local Stack (Docker Compose + Nginx + Prometheus + Grafana)

```bash
./scripts/deploy.sh compose
```

| Service | URL | Default Credentials |
|---|---|---|
| FastAPI (via Nginx) | `http://localhost:8080` | — |
| Swagger UI | `http://localhost:8080/docs` | — |
| Prometheus | `http://localhost:9090` | — |
| Grafana | `http://localhost:3000` | `admin` / `admin` |

> **Security note:** `/metrics` is restricted by Nginx to private/loopback CIDRs. Prometheus scrapes `http://backend:8000/metrics` directly on the internal Docker network.

## 3. Local Kubernetes (Minikube)

```bash
minikube start --cpus=2 --memory=4096
minikube addons enable ingress
minikube addons enable metrics-server
./scripts/deploy.sh minikube
```

Access via port-forward:

```bash
kubectl port-forward -n clouddeploy svc/clouddeploy-backend 8080:80
curl http://127.0.0.1:8080/ready
```
