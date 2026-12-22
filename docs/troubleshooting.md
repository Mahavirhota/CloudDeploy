# Troubleshooting

## Backend `/ready` returns `503 Service Unavailable`
- Check PostgreSQL container/pod status: `docker logs clouddeploy-postgres` or `kubectl logs -n clouddeploy deploy/postgres`.
- Verify `DATABASE_URL` matches `POSTGRES_USER`, `POSTGRES_PASSWORD`, and `POSTGRES_DB`.

## Nginx returns `502 Bad Gateway`
- Ensure the backend container passed its healthcheck: `docker ps` and `docker logs clouddeploy-backend`.
- Confirm `backend:8000` is reachable on the `clouddeploy` Docker network.

## Kubernetes `ImagePullBackOff` on Minikube
- The local image was likely built on the host daemon instead of Minikube's daemon. Run:
  ```bash
  eval "$(minikube -p minikube docker-env)"
  docker build -t clouddeploy-backend:local application/backend
  kubectl rollout restart deployment/clouddeploy-backend -n clouddeploy
  ```

## HPA shows `<unknown>` CPU/memory targets
- Enable metrics-server in Minikube: `minikube addons enable metrics-server`.
- Wait ~60 seconds for metrics collection to populate.

## Prometheus target is `DOWN`
- Verify `http://localhost:9090/targets`.
- Inside Docker Compose, confirm Prometheus can reach `backend:8000/metrics`.

## Terraform `InvalidParameterException` or SSH timeout
- Set `ssh_allowed_cidr` to your current public IP (`/32`) in `terraform/terraform.tfvars`.
- Ensure `key_pair_name` matches an existing EC2 key pair in `var.aws_region`.
