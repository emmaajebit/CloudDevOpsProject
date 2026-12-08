# Remote state in S3 with native S3 state locking (Terraform >= 1.11).
# No DynamoDB table is needed: Terraform writes <key>.tflock using S3 conditional writes.
#
# Environment-specific values (bucket name) are supplied at init time so no
# account-specific names are committed:
#   terraform init -backend-config=backend.hcl
# See backend.hcl.example.
terraform {
  backend "s3" {
    key          = "clouddevopsproject/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
    # bucket       -> backend.hcl
  }
}
