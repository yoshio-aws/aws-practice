terraform {
  required_version = ">= 1.5.0, < 2.0.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.100.0"
    }
  }
}

provider "aws" {
  region = var.region
}

locals {
  common_tags = {
    Project = var.project
    Env     = var.env
  }
}

# モジュール全体への depends_on は付けない。
# VPC・サブネット・S3 Gateway EP は、ECR Interface EP のSGに依存しない。
module "network" {
  source                     = "../../modules/network"
  region                     = var.region
  vpc_name                   = var.vpc_name
  vpc_cidr                   = var.vpc_cidr
  enable_dns_support         = var.enable_dns_support
  enable_dns_hostnames       = var.enable_dns_hostnames
  subnets                    = var.subnets
  igw_name                   = var.igw_name
  route_tables               = var.route_tables
  default_route_cidr         = var.default_route_cidr
  nat_gateways               = var.nat_gateways
  s3_endpoint_name           = var.s3_endpoint_name
  s3_service                 = var.s3_service
  interface_endpoints        = var.interface_endpoints
  private_dns_enabled        = var.private_dns_enabled
  common_tags                = local.common_tags
  endpoint_security_group_id = module.security.security_group_ids["vpce"]
}

module "security" {
  source                = "../../modules/security"
  vpc_id                = module.network.vpc_id
  app_subnet_ids        = module.network.app_subnet_ids
  s3_prefix_list_id     = module.network.s3_prefix_list_id
  security_group_names  = var.security_group_names
  internet_ingress_cidr = var.internet_ingress_cidr
  external_https_cidr   = var.external_https_cidr
  http_port             = var.http_port
  https_port            = var.https_port
  app_https_port        = var.app_https_port
  db_port               = var.db_port
  common_tags           = local.common_tags
}
