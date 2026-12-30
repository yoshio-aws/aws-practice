# VPC・各サブネット
resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = var.enable_dns_support
  enable_dns_hostnames = var.enable_dns_hostnames
  tags                 = merge(var.common_tags, { Name = var.vpc_name })
}

resource "aws_subnet" "this" {
  for_each                = var.subnets
  vpc_id                  = aws_vpc.this.id
  availability_zone       = each.value.az
  cidr_block              = each.value.cidr
  map_public_ip_on_launch = each.value.map_public_ip_on_launch
  tags                    = merge(var.common_tags, { Name = each.key })
}

resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id
  tags   = merge(var.common_tags, { Name = var.igw_name })
}

# 各AZのPublic SubnetにEIP付きのNAT Gatewayを配置
resource "aws_eip" "nat" {
  for_each = var.nat_gateways
  domain   = "vpc"
  tags     = merge(var.common_tags, { Name = "${each.key}-eip" })
}

resource "aws_nat_gateway" "this" {
  for_each          = var.nat_gateways
  allocation_id     = aws_eip.nat[each.key].id
  subnet_id         = aws_subnet.this[each.value].id
  connectivity_type = "public"
  tags              = merge(var.common_tags, { Name = each.key })
  depends_on        = [aws_internet_gateway.this]
}

# localルートはAWSが自動作成する。DBには追加ルートを設定しない。
resource "aws_route_table" "this" {
  for_each = var.route_tables
  vpc_id   = aws_vpc.this.id
  tags     = merge(var.common_tags, { Name = each.key })
}

resource "aws_route" "internet" {
  for_each               = { for name, rt in var.route_tables : name => rt if rt.route_type == "igw" }
  route_table_id         = aws_route_table.this[each.key].id
  destination_cidr_block = var.default_route_cidr
  gateway_id             = aws_internet_gateway.this.id
}

resource "aws_route" "nat" {
  for_each               = { for name, rt in var.route_tables : name => rt if rt.route_type == "nat" }
  route_table_id         = aws_route_table.this[each.key].id
  destination_cidr_block = var.default_route_cidr
  nat_gateway_id         = aws_nat_gateway.this[each.value.nat_gateway].id
}

resource "aws_route_table_association" "this" {
  for_each       = var.subnets
  subnet_id      = aws_subnet.this[each.key].id
  route_table_id = aws_route_table.this[each.value.route_table].id
}

# S3 Gateway EndpointはApp用RTに関連付ける。S3ルートはAWSが追加する。
resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.this.id
  service_name      = "com.amazonaws.${var.region}.${var.s3_service}"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [for name, rt in var.route_tables : aws_route_table.this[name].id if rt.route_type == "nat"]
  tags              = merge(var.common_tags, { Name = var.s3_endpoint_name })
}

# ECR API/DKRはApp Private SubnetごとにENIを配置。
resource "aws_vpc_endpoint" "ecr" {
  for_each            = var.interface_endpoints
  vpc_id              = aws_vpc.this.id
  service_name        = "com.amazonaws.${var.region}.${each.value}"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = [for name, subnet in var.subnets : aws_subnet.this[name].id if subnet.role == "app"]
  security_group_ids  = [var.endpoint_security_group_id]
  private_dns_enabled = var.private_dns_enabled
  tags                = merge(var.common_tags, { Name = each.key })
}
