# 🚀 Production-Ready AWS Cloud Infrastructure Using Terraform

Multi-tier AWS infrastructure provisioned using Terraform, featuring Application Load Balancing, Auto Scaling, private networking, RDS MySQL, and centralized monitoring.

## 📌 Problem Statement

Deploying applications on a single EC2 instance creates challenges such as single points of failure, limited scalability, security risks, and difficult infrastructure management.

This project addresses these challenges by implementing a structured AWS infrastructure using Terraform, with separate network tiers, load balancing, private application servers, managed database services, and centralized monitoring.

## 🎯 What We're Building

A multi-tier AWS infrastructure across two Availability Zones in the Mumbai region (`ap-south-1`).

The development environment includes:
- Public and private subnets within a custom VPC.
- Internet-facing Application Load Balancer.
- Private EC2 instances managed by an Auto Scaling Group.
- Private Amazon RDS MySQL database.
- NAT Gateway for outbound internet access.
- IAM and Systems Manager for secure instance management.
- CloudWatch for monitoring and log collection.
- S3 remote Terraform state with native state locking.

## 🏗️ Architecture

### AWS Infrastructure Architecture

![AWS Infrastructure Architecture](docs/architecture.png)

## 🔄 How Our Solution Solves the Problem

| Problem | Solution |
|---|---|
| Single point of failure | Auto Scaling Group maintains multiple EC2 instances |
| Traffic management | Application Load Balancer distributes incoming requests |
| Public application exposure | EC2 instances run in private subnets |
| Database exposure | RDS is deployed without public accessibility |
| Uncontrolled network access | Security Groups restrict tier-to-tier communication |
| Manual infrastructure management | Terraform provisions infrastructure as code |
| Difficult server administration | AWS Systems Manager Session Manager |
| Limited monitoring | CloudWatch metrics, alarms, and centralized logs |

## ☁️ AWS Services Used

| Service | Role |
|---|---|
| Amazon VPC | Provides an isolated cloud network |
| Subnets | Separate public, application, and database tiers |
| Internet Gateway | Enables internet access for public resources |
| NAT Gateway | Provides outbound internet access to private instances |
| Route Tables | Control network traffic routing |
| Security Groups | Control resource-level network access |
| Application Load Balancer | Distributes HTTP traffic to healthy targets |
| Amazon EC2 | Hosts Nginx web servers |
| Auto Scaling Group | Maintains and scales EC2 capacity |
| Launch Template | Defines EC2 configuration and User Data |
| Amazon RDS MySQL | Provides managed relational database |
| Amazon S3 | Stores Terraform state and application logs separately |
| AWS IAM | Manages instance permissions |
| AWS Systems Manager | Provides secure EC2 administration |
| Amazon CloudWatch | Collects logs, metrics, and alarms |

### Technologies

| Technology | Role |
|---|---|
| Terraform | Infrastructure as Code |
| Amazon Linux 2023 | EC2 operating system |
| Nginx | Web server |
| MySQL | Relational database |
| Git & GitHub | Version control and source code management |

## 🔑 Key Concepts

### 1. Architecture Flow

- Internet users access the application through the public Application Load Balancer.
- The ALB forwards HTTP requests to healthy EC2 instances.
- EC2 instances run Nginx inside private application subnets.
- RDS MySQL runs inside private database subnets.
- Security Groups control communication between infrastructure tiers.
- SSM provides secure administrative access without public SSH.

### 2. End-to-End Flow Example

1. A user opens the Application Load Balancer DNS URL.
2. The ALB receives the HTTP request on port 80.
3. The target group identifies healthy EC2 instances.
4. The request is forwarded to an EC2 instance running Nginx.
5. Nginx returns the static HTML homepage to the user.

### 3. Why This Design?

- **Security:** Application and database servers are not directly exposed to the internet.
- **Scalability:** Auto Scaling supports changes in application capacity.
- **Availability:** ALB and application instances span two Availability Zones.
- **Manageability:** Terraform provides repeatable infrastructure provisioning.
- **Monitoring:** CloudWatch provides centralized visibility into system and Nginx logs.

### 4. What You'll Deploy

- 1 custom VPC (`10.0.0.0/16`).
- 6 subnets across 2 Availability Zones.
- 1 Internet Gateway and 1 NAT Gateway.
- 1 Application Load Balancer.
- 1 Auto Scaling Group with 2–4 EC2 instances.
- 1 private RDS MySQL instance.
- IAM roles, Security Groups, and SSM access.
- CloudWatch log groups and CPU alarms.
- S3 application logs bucket and separate Terraform state bucket.

## 🧪 Validation

| Test | Result |
|---|---|
| Application access through ALB | Successful |
| HTTP response | 200 OK |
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
production-ready-aws-terraform/
├── bootstrap/
├── environments/
│   ├── dev/
│   ├── staging/
│   └── prod/
├── modules/
├── .gitignore
└── README.md
```

Only the development environment is currently implemented and deployed. Staging and production are placeholders.

## 🗄️ Terraform Remote State

- Backend: Amazon S3
- State key: `dev/terraform.tfstate`
- Region: `ap-south-1`
- Encryption: Enabled
- Locking: Native S3 lockfile (`use_lockfile = true`)

## 🚀 Deployment

```bash
git clone https://github.com/YogeshCloudLabs/production-ready-aws-terraform.git

cd production-ready-aws-terraform/environments/dev

terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
```

Retrieve the application URL:

```bash
terraform output -raw application_url
```

## ⚠️ Limitations

- The current Nginx page is static; it is not integrated with RDS.
- One NAT Gateway is used for development cost savings.
- Actual load-based Auto Scaling testing is not yet completed.
- ALB currently uses HTTP; HTTPS is not configured.

## 🔧 Troubleshooting

- **ALB targets unhealthy:** Check Nginx status, target group health checks, and Security Groups.
- **EC2 cannot connect to RDS:** Check the RDS endpoint, port 3306, Security Groups, and subnet routing.

## 🧹 Cleanup

Navigate to `environments/dev` and run `terraform plan -destroy` to review the resources planned for deletion.

Run `terraform destroy` only after reviewing the plan and confirming database snapshot and data-retention requirements.

## 👨‍💻 Author

**Yogesh Dhotre**

- GitHub: [YogeshCloudLabs](https://github.com/YogeshCloudLabs)
- Project: [Production-Ready AWS Cloud Infrastructure Using Terraform](https://github.com/YogeshCloudLabs/production-ready-aws-terraform)

**Focus:** AWS | Terraform | Cloud Infrastructure | DevOps