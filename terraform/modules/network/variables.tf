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

variable "common_tags" {
  type = map(string)
}

variable "endpoint_security_group_id" {
  type = string
}
