# eks-platform

An EKS platform built from three Terraform modules, with Argo CD for GitOps and Prometheus + Grafana for monitoring.

```mermaid
flowchart LR
  TF[Terraform] --> VPC[VPC: 2 AZs, public + private, NAT]
  TF --> EKS[EKS + managed node group]
  TF --> ECR[ECR, immutable tags, scan on push]
  EKS --> EBS[EBS CSI driver via IRSA]
  EKS --> ARGO[Argo CD] --> CFG[gitops/config]
  EKS --> MON[Prometheus + Grafana]
```

## Design

- Worker nodes run in private subnets.
- Cluster access uses EKS access entries. API, audit and authenticator logs are on.
- The EBS CSI driver gets its own IAM role through IRSA, not the node role.
- Infrastructure and add-ons are separate states, so the Helm provider is configured only after the cluster exists.
- Argo CD keeps the application namespace, quota and limits equal to git.

## Run

Needs AWS credentials, Terraform >= 1.8, AWS CLI and kubectl.

```bash
make test      # module tests with a mocked provider
make up        # VPC, EKS, ECR
make addons    # Argo CD, Prometheus, Grafana
make gitops    # hand platform config to Argo CD
make destroy
```

**Cost:** the EKS control plane, two nodes and a NAT gateway are billed by the hour. Run `make destroy` when done.

The application that runs here is in [three-tier-delivery](https://github.com/zaynisthatu/three-tier-delivery).

Test results: [docs/TEST_OUTPUT.md](docs/TEST_OUTPUT.md)
