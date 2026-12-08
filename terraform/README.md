# ☁️ Cloud DevOps Project (Terraform Infrastructure Provisioning)

This project provisions a basic CI/CD infrastructure on **AWS** using **Terraform** with modular design and remote backend. The setup includes a Jenkins server, VPC networking, security groups, monitoring, and backend state management with S3.

---

## 🚀 Project Overview

This project is part of a Cloud DevOps Graduation Program and demonstrates Infrastructure as Code (IaC) best practices using Terraform. It automates the provisioning of:

- Virtual Private Cloud (VPC)
- Public Subnet
- Internet Gateway (IGW)
- Network ACLs
- EC2 instance for Jenkins
- Security Groups
- S3 Backend for Terraform State
- DynamoDB for State Locking
- CloudWatch Monitoring

---

## 📁 Project Structure

```bash
CloudDevOpsProject/
├── terraform/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── backend.tf
│   ├── terraform.tfvars
│   ├── modules/
│   │   ├── network/
│   │   │   └── (VPC, subnet, IGW, ACL...)
│   │   └── server/
│   │       └── (EC2 instance, SG...)
│   └── .gitignore
├── README.md
└── jenkins-pass.txt (excluded from Git)
```
## 🌐 Infrastructure Diagram
```
          +------------------------+
          |     Internet Gateway   |
          +-----------+------------+
                      |
              +-------v--------+
              |    Public Subnet |
              +--------+--------+
                       |
              +--------v--------+
              |    EC2 (Jenkins) |
              |  Security Group  |
              +------------------+

```
## ✅ Prerequisites
- AWS account with programmatic access
- Terraform installed locally (v1.8.4)
- Git
- SSH key pair for EC2 access



## Remote state (S3 with native locking)

State is stored in S3 and locked with `use_lockfile = true` (Terraform >= 1.11); no DynamoDB table is required.

```bash
# One-time: create a private, versioned, encrypted state bucket
aws s3api create-bucket --bucket <your-terraform-state-bucket> --region us-east-1
aws s3api put-bucket-versioning --bucket <your-terraform-state-bucket> \
  --versioning-configuration Status=Enabled
aws s3api put-bucket-encryption --bucket <your-terraform-state-bucket> \
  --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'
aws s3api put-public-access-block --bucket <your-terraform-state-bucket> \
  --public-access-block-configuration BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true

cp backend.hcl.example backend.hcl   # set your bucket name
terraform init -backend-config=backend.hcl
# If you already have local state: terraform init -migrate-state -backend-config=backend.hcl
```

The identity running Terraform needs `s3:ListBucket` on the bucket and `s3:GetObject`, `s3:PutObject`, `s3:DeleteObject` on the state key and its `.tflock` object.
