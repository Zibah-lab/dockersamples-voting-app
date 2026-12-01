# Example Voting App — DevOps Capstone 1

A hardened, Kubernetes-ready distributed voting application built with Python (`vote`), Node.js (`result`), .NET 7 (`worker`), Redis, and PostgreSQL, provisioned on **GCP GKE** with **Terraform**, packaged as a single **Umbrella Helm Chart**, and automated via **GitHub Actions CI/CD**.

## Repository Structure

```text
example-voting-app/
├── .github/workflows/ci-cd.yml    # Test -> Build -> Trivy Scan -> Push -> Helm Deploy
├── vote/                          # Python voting frontend (pinned base, UID 10001)
├── result/                        # Node.js live results UI (pinned base, UID 10001)
├── worker/                        # .NET 7 vote processor (pinned base, UID 10001)
├── terraform/                     # GCP GKE cluster IaC in the default VPC
├── helm/voting-app/               # Umbrella Helm chart (vote, result, worker, redis, db + Secret)
├── docs/architecture.md           # Mermaid.js CI/CD & GKE architecture diagram
└── docker-compose.yml             # Local development stack
```

---

## 1. Local Verification (Docker Compose)

```powershell
cd example-voting-app
docker compose up --build -d
```

- **Vote UI:** `http://localhost:8080`
- **Result UI:** `http://localhost:8081`
- **Verify non-root user (`uid=10001`):**
  ```powershell
  docker compose exec vote id
  docker compose exec result id
  docker compose exec worker id
  ```
- **Tear down:** `docker compose down -v`

---

## 2. Provision GKE Cluster with Terraform

1. Authenticate `gcloud` and Application Default Credentials:
   ```powershell
   gcloud auth login
   gcloud auth application-default login
   gcloud config set project YOUR_GCP_PROJECT_ID
   ```
2. Copy the example variables file (kept out of Git by `.gitignore`):
   ```powershell
   cd terraform
   Copy-Item terraform.tfvars.example terraform.tfvars
   # Edit terraform.tfvars with your project_id
   ```
3. Initialize, validate, and apply:
   ```powershell
   terraform init
   terraform validate
   terraform apply -auto-approve
   ```
4. Configure `kubectl`:
   ```powershell
   # Run the command returned by:
   terraform output -raw kubeconfig_command
   kubectl get nodes
   ```
5. **Lifecycle drill (destroy & recreate cleanly):**
   ```powershell
   terraform destroy -auto-approve
   terraform apply -auto-approve
   ```

---

## 3. Deploy with Helm

Validate the chart locally:
```powershell
helm lint ./helm/voting-app
helm template voting-app ./helm/voting-app
```

Install or upgrade on GKE (never commit passwords to Git; pass at deploy time or rely on the generated K8s `Secret`):
```powershell
helm upgrade --install voting-app ./helm/voting-app `
  -n voting-app --create-namespace `
  --set postgres.auth.password="YOUR_STRONG_PASSWORD"

kubectl get pods,svc -n voting-app
```

---

## 4. GitHub Actions CI/CD Secrets

Configure the following secrets in **GitHub Repository $\rightarrow$ Settings $\rightarrow$ Secrets and variables $\rightarrow$ Actions**:

| Secret | Purpose |
| :--- | :--- |
| `REGISTRY_URL` | Target registry & namespace (e.g. `ghcr.io/zibah-lab` or `docker.io/username`) |
| `REGISTRY_USERNAME` | Registry username |
| `REGISTRY_TOKEN` | Registry Personal Access Token / password |
| `KUBE_CONFIG_DATA` | Base64-encoded kubeconfig for cluster access (e.g., ServiceAccount kubeconfig) |
| `POSTGRES_PASSWORD` | *(Optional)* Explicit PostgreSQL password passed to the Helm `Secret` |

---

## 5. Live Rollback Drill

```powershell
# 1. Inspect release history
helm history voting-app -n voting-app

# 2. Ship a broken release intentionally
helm upgrade voting-app ./helm/voting-app -n voting-app --set vote.image.tag=broken-tag-999

# 3. Observe ImagePullBackOff on the vote pod
kubectl get pods -n voting-app

# 4. Roll back to the previous healthy revision (e.g. revision 1)
helm rollback voting-app 1 -n voting-app

# 5. Confirm recovery
kubectl get pods -n voting-app
```

---

## Architecture

See [docs/architecture.md](docs/architecture.md) for the full Mermaid.js CI/CD and Kubernetes architecture diagram.
