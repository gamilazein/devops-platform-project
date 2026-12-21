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



# The network: VPC, subnets, internet gateway, NAT gateway, route tables
# A module = a ready-made package of Terraform code someone else wrote. Instead of writing ~20 blocks (VPC, subnets, gateways, routes) by hand, this one block creates them all. vpc is our name for it.

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"   # the official VPC module
  version = "~> 6.0"                          # any 6.x version

  name = "devops-platform-vpc"                # name shown in the AWS console
  cidr = "10.0.0.0/16"                        # the whole VPC: 10.0.___.___

  azs             = ["eu-north-1a", "eu-north-1b"]    # 2 data centers
  public_subnets  = ["10.0.1.0/24", "10.0.2.0/24"]    # public:  10.0.1.___ (a), 10.0.2.___ (b)
  private_subnets = ["10.0.11.0/24", "10.0.12.0/24"]  # private: 10.0.11.___ (a), 10.0.12.___ (b)

  enable_nat_gateway = true                   # private machines can go OUT
  single_nat_gateway = true                   # only one NAT (cheaper)

  public_subnet_tags = {
    "kubernetes.io/role/elb" = 1              # EKS: public load balancers go here
  }
  private_subnet_tags = {
    "kubernetes.io/role/internal-elb" = 1     # EKS: internal load balancers go here
  }
}



# The Kubernetes cluster: control plane (run by AWS) + worker machines
module "eks" {
  source  = "terraform-aws-modules/eks/aws"   # the official EKS module
  version = "~> 21.0"                         # any 21.x version

  name = "devops-platform"                    # the cluster's name in AWS
  kubernetes_version = "1.35"                 # pin the Kubernetes version (use the number AWS gave you)
 
 
  endpoint_public_access                   = true   # kubectl on your laptop can reach the cluster's API
  enable_cluster_creator_admin_permissions = true   # gamila-cli (who creates it) becomes cluster admin

  vpc_id     = module.vpc.vpc_id              # put the cluster in OUR VPC
  subnet_ids = module.vpc.private_subnets     # worker machines go in the PRIVATE subnets

  addons = {                                  # core Kubernetes parts, installed and updated by AWS
    vpc-cni                = { before_compute = true }  # gives pods IP addresses from the VPC
    eks-pod-identity-agent = { before_compute = true }  # lets pods get AWS permissions (needed by EKS)
    kube-proxy             = {}               # routes traffic to Services (you know it from kind)
    coredns                = {}               # DNS: turns "backend" into an IP (you know it from kind)
  }

  eks_managed_node_groups = {                 # the worker machines
    default = {
      instance_types = ["t3.small"]           # machine size: 2 vCPU, 2 GB memory
      min_size       = 1                      # never fewer than 1 machine
      max_size       = 2                      # never more than 2
      desired_size   = 2                      # start with 2 (one per zone)
    }
  }
}