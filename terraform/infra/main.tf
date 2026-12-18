terraform {                                   # settings for Terraform itself
  required_version = ">= 1.10"                # needs 1.10+ (for the S3 lock below; you have 1.17)

  required_providers {
    aws = {
      source  = "hashicorp/aws"               # same AWS plugin as bootstrap
      version = "~> 6.0"
    }
  }

  backend "s3" {                              # NEW: keep the state in S3, not on the laptop
    bucket       = "gamila-devops-tfstate-299284685614"  # the bucket bootstrap created
    key          = "infra/terraform.tfstate"  # the file's path inside the bucket
    region       = "eu-north-1"               # where the bucket is
    encrypt      = true                       # store the state encrypted
    use_lockfile = true                       # lock the state while a command runs
  }
}

provider "aws" {
  region = "eu-north-1"                       # create infra resources in Stockholm too
}

# Image storage for the backend app
resource "aws_ecr_repository" "backend" {
  name         = "devops-platform/backend"   # repository name in AWS
  force_delete = true                         # allow destroy even if images are inside

  image_scanning_configuration {
    scan_on_push = true                       # AWS scans every pushed image for known vulnerabilities
  }
}

# Image storage for the frontend app
resource "aws_ecr_repository" "frontend" {
  name         = "devops-platform/frontend"
  force_delete = true

  image_scanning_configuration {
    scan_on_push = true
  }
}