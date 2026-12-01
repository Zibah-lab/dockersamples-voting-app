# Architecture Diagram — Example Voting App (Capstone 1)

This document illustrates both the **GitHub Actions CI/CD delivery pipeline** and the **GCP GKE Kubernetes runtime architecture** provisioned via Terraform and deployed via Helm.

```mermaid
flowchart TB
    subgraph CI_CD["GitHub Actions CI/CD (.github/workflows/ci-cd.yml)"]
        GH["Git Push to main"] --> Test["Test & Lint (Python, Node, .NET, Helm Lint)"]
        Test --> Build["Docker Build (SHA Tag)"]
        Build --> Trivy["Trivy Vulnerability Scan"]
        Trivy --> Registry["Push to Container Registry (REGISTRY_URL)"]
        Registry --> HelmDeploy["Helm Upgrade --install (SHA Tag)"]
    end

    subgraph K8s["GCP GKE Cluster (voting-app-gke via Terraform)"]
        subgraph AppNS["Namespace: voting-app"]
            Vote["vote (Python / Gunicorn :80)"] --> Redis[("redis (:6379)")]
            Redis --> Worker["worker (.NET 7)"]
            Worker --> DB[("db / PostgreSQL 15 (:5432)")]
            DB --> Result["result (Node.js :8081)"]
            Secret["K8s Secret: postgres-secret"] -.-> DB
            Secret -.-> Worker
            Secret -.-> Result
        end
    end

    HelmDeploy --> AppNS
```
