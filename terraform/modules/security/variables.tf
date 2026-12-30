variable "vpc_id" {
  type = string
}

variable "app_subnet_ids" {
  type = map(string)
}

variable "s3_prefix_list_id" {
  type = string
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

variable "common_tags" {
  type = map(string)
}
