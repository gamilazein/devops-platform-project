terraform {
  required_version = ">= 1.6"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "eu-north-1"
}

resource "aws_s3_bucket" "tf_state" {
  bucket = "gamila-devops-tfstate-299284685614"

  tags = {
    Project   = "devops-platform-project"
    ManagedBy = "terraform"
  }
}