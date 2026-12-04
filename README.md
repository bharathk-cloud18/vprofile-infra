# VProfile EKS Infrastructure

Terraform configuration for a minimal Amazon EKS cluster in `us-east-1`.
It creates a VPC with two public subnets, an internet gateway, an EKS cluster,
and a managed node group. There are no private subnets or NAT gateways.

The EBS CSI driver EKS add-on is configured with IAM Roles for Service
Accounts (IRSA). The add-on manages its Kubernetes service account.

## Requirements

- Terraform
- AWS CLI configured with credentials authorized to create the required EKS,
  EC2, IAM, and S3 resources
- An existing S3 bucket named `git-ops-terraform` in `us-east-1` for Terraform
  state
- `kubectl` to connect to the cluster

## Deploy

From this directory, initialize the S3 backend and review the plan:

```shell
terraform init
terraform plan
```

Create the infrastructure:

```shell
terraform apply
```

Configure `kubectl` to access the cluster:

```shell
aws eks update-kubeconfig \
  --region us-east-1 \
  --name vprofile-eks-cluster
kubectl get nodes
```

Terraform outputs the cluster endpoint, name, and ARN.

## Configuration

Defaults are declared in `variables.tf`:

| Variable | Default |
| --- | --- |
| `region` | `us-east-1` |
| `cluster_name` | `vprofile-eks-cluster` |
| `vpc_cidr` | `10.0.0.0/16` |
| `availability_zones` | `us-east-1a`, `us-east-1b` |
| `public_subnet_cidrs` | `10.0.1.0/24`, `10.0.2.0/24` |
| `node_instance_type` | `t3.large` |
| `node_min_size` / `node_max_size` / `node_desired_size` | `1` / `2` / `1` |

Override defaults with a `terraform.tfvars` file or `-var` arguments.
The S3 backend is configured in `backend.tf`; its bucket must exist before
running `terraform init`.

## Other files

- `argocd-ingress.yaml` is a sample ALB ingress for Argo CD. Update its host
  and configure the required AWS Load Balancer Controller and TLS certificate
  for your environment before applying it.
- `iam_policy.json` contains IAM permissions for the AWS Load Balancer
  Controller; it is not attached or deployed by this Terraform configuration.

## Cost and network notes

Worker nodes run in public subnets and can receive public IP addresses. The
EKS API endpoint is public. This configuration creates no NAT gateways, but
EKS control-plane charges and the running EC2 node incur AWS charges.

To delete the infrastructure, run `terraform destroy`. This also deletes
cluster resources; back up anything you need first.
