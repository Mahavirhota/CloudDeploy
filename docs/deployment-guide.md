# Deployment Guide

## CI/CD Flow

1. **Pull request / Push (`ci.yml`)**: Runs Ruff lint, Pytest suite, Docker Compose config validation, Terraform `fmt` + `validate`, Kubernetes manifest dry-run, and Docker build check.
2. **Security scan (`security-scan.yml`)**: Runs Trivy against repository files/IaC/secrets and the built container image, failing on `HIGH`/`CRITICAL` fixable findings.
3. **Build & deploy (`deploy.yml`)**: On `main` (or manual dispatch), builds and pushes an immutable SHA-tagged image to Amazon ECR via OIDC, then deploys to Kubernetes when `KUBECONFIG_B64` is configured.

## GitHub Repository Configuration

**Variables (`Settings > Secrets and variables > Actions > Variables`):**
- `AWS_REGION` (default: `us-east-1`)
- `ECR_REPOSITORY` (default: `clouddeploy-backend`)
- `AWS_DEPLOY_ROLE_ARN` (IAM role trusted by GitHub OIDC for ECR push)

**Secrets:**
- `KUBECONFIG_B64` (base64-encoded kubeconfig for automated K8s deployment; optional)

## Provisioning AWS Infrastructure with Terraform

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars (restrict ssh_allowed_cidr to your IP)
terraform init
terraform plan
terraform apply
```

## Configuring the EC2 Host with Ansible

```bash
cp ansible/inventory/hosts.ini.example ansible/inventory/hosts.ini
# Update ansible_host with `terraform output -raw app_server_public_ip`
ansible-playbook -i ansible/inventory/hosts.ini ansible/playbooks/configure-server.yml
```

## Rollback & Backups

- **Database backup:** `./scripts/backup.sh` (stores compressed SQL dumps in `backups/`, keeps last 7).
- **Kubernetes rollback:** `kubectl rollout undo deployment/clouddeploy-backend -n clouddeploy`.
- **Teardown:** `./scripts/cleanup.sh compose --volumes` or `./scripts/cleanup.sh minikube`.
