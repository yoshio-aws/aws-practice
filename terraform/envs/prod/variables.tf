variable "region" {
  type = string
}

variable "vpc_name" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

variable "enable_dns_support" {
  type = bool
}

variable "enable_dns_hostnames" {
  type = bool
}

variable "subnets" {
  type = map(object({
    az                      = string
    cidr                    = string
    role                    = string
    route_table             = string
    map_public_ip_on_launch = bool
  }))
}

variable "igw_name" {
  type = string
}

variable "route_tables" {
  type = map(object({
    route_type  = string
    nat_gateway = optional(string)
  }))
}

variable "default_route_cidr" {
  type = string
}

variable "nat_gateways" {
  type = map(string)
}

variable "s3_endpoint_name" {
  type = string
}

variable "s3_service" {
  type = string
}

variable "interface_endpoints" {
  type = map(string)
}

variable "private_dns_enabled" {
  type = bool
}

variable "security_group_names" {
  type = map(string)
}

variable "internet_ingress_cidr" {
  type = string
}

variable "external_https_cidr" {
  type = string
}

variable "http_port" {
  type = number
}

variable "https_port" {
  type = number
}

variable "app_https_port" {
  type = number
}

variable "db_port" {
  type = number
}

variable "project" {
  type = string
}

variable "env" {
  type = string
}
