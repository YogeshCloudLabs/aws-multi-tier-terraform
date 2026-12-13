# 🚀 Multi-Tier AWS Infrastructure with Terraform

Multi-tier AWS infrastructure provisioned using Terraform, featuring Application Load Balancing, Auto Scaling, private networking, RDS MySQL, and centralized monitoring.

## 📌 Problem Statement

Deploying applications on a single EC2 instance creates single points of failure, limited scalability, security risks, and difficult infrastructure management.

This project addresses these challenges with separate network tiers, load balancing, private application servers, a managed database, and centralized monitoring, all defined in Terraform.

## 🏗️ Architecture

<img src="docs/architecture.png" alt="AWS infrastructure architecture" width="700">

## 🎯 What We Built

A development environment in the Mumbai region (`ap-south-1`):

- 1 custom VPC (`10.0.0.0/16`) with 6 public, application, and database subnets across 2 Availability Zones
- 1 Internet Gateway and 1 NAT Gateway for outbound access
- 1 internet-facing Application Load Balancer
- 1 Auto Scaling Group with 2–4 private EC2 instances (Amazon Linux 2023, Nginx)
- 1 private Amazon RDS MySQL instance
- IAM roles, Security Groups, and Systems Manager access
- CloudWatch log groups and CPU alarms
- An S3 bucket for application logs and a separate one for Terraform state

## 🔄 How It Solves the Problem

| Problem | Solution |
|---|---|
| Single application server | Auto Scaling Group maintains multiple EC2 instances |
| Traffic management | Application Load Balancer distributes incoming requests |
| Public application exposure | EC2 instances run in private subnets |
| Database exposure | RDS is deployed without public accessibility |
| Uncontrolled network access | Security Groups restrict tier-to-tier communication |
| Manual infrastructure management | Terraform provisions infrastructure as code |
| Difficult server administration | AWS Systems Manager Session Manager, no public SSH |
| Limited monitoring | CloudWatch metrics, alarms, and centralized logs |

## 🔑 Request Flow

1. A user opens the Application Load Balancer DNS URL.
2. The ALB receives the HTTP request on port 80.
3. The request is forwarded to a healthy EC2 instance in a private subnet.
4. Nginx returns the static HTML homepage.

## 🧪 Validation

| Test | Result |
|---|---|
| Application access through ALB | Successful (200 OK) |
| ALB target health | Both targets healthy |
| EC2 public IP | Not assigned |
| RDS public accessibility | Disabled |
| EC2-to-RDS connectivity | Tested |
| SSM Session Manager | Working |
| CloudWatch log collection | Tested |
| Auto Scaling policies | Configured |
| Terraform validation | Passed |

## 📁 Project Structure

```text
aws-multi-tier-terraform/
├── bootstrap/      # Creates the Terraform state bucket
├── terraform/      # Development environment
├── docs/
│   └── architecture.png
├── .gitignore
└── README.md
```

## 🗄️ Terraform Remote State

- Backend: Amazon S3
- State key: `dev/terraform.tfstate`
- Region: `ap-south-1`
- Encryption: Enabled
- Locking: Native S3 lockfile (`use_lockfile = true`)

## 🚀 Deployment

**Prerequisites:** Terraform, AWS CLI, and configured AWS credentials.

```bash
git clone https://github.com/YogeshCloudLabs/aws-multi-tier-terraform.git
cd aws-multi-tier-terraform

# First time only: create the state bucket
cd bootstrap
terraform init
terraform apply

# Deploy the infrastructure
cd ../terraform
terraform init
terraform validate
terraform plan
terraform apply
```

Set your own values using `terraform.tfvars.example`, and check the bucket name in `backend.tf`.

Get the application URL:

```bash
terraform output -raw application_url
```

## ⚠️ Limitations

- The Nginx page is static and not integrated with RDS.
- One NAT Gateway and one RDS instance are used, so these are single points of failure.
- Load-based Auto Scaling testing is not yet completed.
- The ALB uses HTTP; HTTPS is not configured.

## 🧹 Cleanup

In `terraform/`, run `terraform plan -destroy` to review what will be deleted. Run `terraform destroy` only after confirming database snapshot and data-retention requirements.

## 👨‍💻 Author

**Yogesh Dhotre**

- GitHub: [YogeshCloudLabs](https://github.com/YogeshCloudLabs)
- Project: [Multi-Tier AWS Infrastructure with Terraform](https://github.com/YogeshCloudLabs/aws-multi-tier-terraform)

**Focus:** AWS | Terraform | Cloud Infrastructure | DevOps