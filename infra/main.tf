terraform {
  required_version = ">= 1.8"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.region
  default_tags {
    tags = { Project = var.name, ManagedBy = "terraform" }
  }
}

variable "region" {
  type    = string
  default = "us-east-1"
}
variable "name" {
  type    = string
  default = "platform"
}
variable "cidr" {
  type    = string
  default = "10.30.0.0/16"
}
variable "kubernetes_version" {
  type    = string
  default = "1.36"
}
variable "instance_type" {
  type    = string
  default = "t3.large"
}
variable "node_count" {
  type    = number
  default = 2
  validation {
    condition     = var.node_count >= 2
    error_message = "Use at least 2 nodes so a node can be drained."
  }
}
variable "public_access_cidrs" {
  description = "Who can reach the Kubernetes API. Narrow this to your own IP where possible."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

module "network" {
  source = "./modules/network"
  name   = var.name
  cidr   = var.cidr
  azs    = ["${var.region}a", "${var.region}b"]
}

module "registry" {
  source       = "./modules/registry"
  repositories = ["shop/api", "shop/web"]
}

module "eks" {
  source              = "./modules/eks"
  name                = var.name
  kubernetes_version  = var.kubernetes_version
  subnet_ids          = module.network.private_subnet_ids
  instance_type       = var.instance_type
  node_count          = var.node_count
  public_access_cidrs = var.public_access_cidrs
  depends_on          = [module.network]
}

output "cluster_name" { value = module.eks.cluster_name }
output "region" { value = var.region }
output "repository_urls" { value = module.registry.urls }
