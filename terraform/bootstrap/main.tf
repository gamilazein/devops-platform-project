terraform {                                   # settings for Terraform itself
  required_version = ">= 1.6"                 # needs Terraform 1.6 or newer

  required_providers {                        # plugins this code needs
    aws = {
      source  = "hashicorp/aws"               # official AWS plugin, published by HashiCorp
      version = "~> 6.0"                      # any 6.x version, never 7.0
    }
  }
}

provider "aws" {                              # settings for the AWS plugin
  region = "eu-north-1"                       # create everything in Stockholm
}

# 1. The bucket that will hold Terraform's state
resource "aws_s3_bucket" "tf_state" {         # type: S3 bucket, our name: tf_state
  bucket = "gamila-devops-tfstate-299284685614"  # real name in AWS (must be unique worldwide)

  tags = {                                    # labels to recognize it
    Project   = "devops-platform-project"
    ManagedBy = "terraform"
  }

  lifecycle {                                 # special rules for this resource
    prevent_destroy = true                    # Terraform may NEVER delete this bucket
  }
}

# 2. Versioning: keep old versions of every file in the bucket
resource "aws_s3_bucket_versioning" "tf_state" {
  bucket = aws_s3_bucket.tf_state.id          # which bucket: the one above (type.name.attribute)

  versioning_configuration {
    status = "Enabled"                        # turn versioning on
  }
}

# 3. Encryption: store every file in the bucket encrypted
resource "aws_s3_bucket_server_side_encryption_configuration" "tf_state" {
  bucket = aws_s3_bucket.tf_state.id          # which bucket: the one above

  rule {                                      # one encryption rule
    apply_server_side_encryption_by_default { # encrypt every file automatically
      sse_algorithm = "AES256"                # encryption method: AES-256, managed by S3
    }
  }
}

# 4. Block public access: nothing in this bucket can ever be public
resource "aws_s3_bucket_public_access_block" "tf_state" {
  bucket = aws_s3_bucket.tf_state.id          # which bucket: the one above

  block_public_acls       = true              # refuse new "public" permissions on files
  block_public_policy     = true              # refuse bucket policies that make it public
  ignore_public_acls      = true              # ignore any "public" permission that already exists
  restrict_public_buckets = true              # even if a public policy exists, only allow access from your own account and AWS services
}