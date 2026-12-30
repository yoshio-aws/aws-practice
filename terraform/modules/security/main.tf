# SG本体とルールを分離し、SG相互参照による循環依存を避ける。
# AWS providerはSG新規作成時のデフォルト全許可egressを除去する。
resource "aws_security_group" "this" {
  for_each    = var.security_group_names
  name        = each.value
  description = "Security group for ${each.key}"
  vpc_id      = var.vpc_id
  tags        = merge(var.common_tags, { Name = each.value })

  lifecycle {
    precondition {
      condition     = length(var.app_subnet_ids) > 0
      error_message = "At least one App Private Subnet is required."
    }
  }
}

locals {
  ingress_cidr = {
    alb-http  = { sg = "alb", port = var.http_port, cidr = var.internet_ingress_cidr }
    alb-https = { sg = "alb", port = var.https_port, cidr = var.internet_ingress_cidr }
  }

  ingress_sg = {
    app-from-alb   = { sg = "app", port = var.app_https_port, peer = "alb" }
    db-from-app    = { sg = "db", port = var.db_port, peer = "app" }
    db-from-lambda = { sg = "db", port = var.db_port, peer = "lambda_db" }
    vpce-from-app  = { sg = "vpce", port = var.https_port, peer = "app" }
  }

  egress_sg = {
    alb-to-app   = { sg = "alb", port = var.app_https_port, peer = "app" }
    app-to-db    = { sg = "app", port = var.db_port, peer = "db" }
    app-to-vpce  = { sg = "app", port = var.https_port, peer = "vpce" }
    lambda-to-db = { sg = "lambda_db", port = var.db_port, peer = "db" }
  }

  # 暫定。決済API・Secrets Manager等。HTTPS以外を許可しない。
  egress_cidr = {
    app-https    = { sg = "app", port = var.https_port, cidr = var.external_https_cidr }
    lambda-https = { sg = "lambda_db", port = var.https_port, cidr = var.external_https_cidr }
  }
}

resource "aws_vpc_security_group_ingress_rule" "cidr" {
  for_each          = local.ingress_cidr
  security_group_id = aws_security_group.this[each.value.sg].id
  ip_protocol       = "tcp"
  from_port         = each.value.port
  to_port           = each.value.port
  cidr_ipv4         = each.value.cidr
  tags              = merge(var.common_tags, { Name = each.key })
}

resource "aws_vpc_security_group_ingress_rule" "sg" {
  for_each                     = local.ingress_sg
  security_group_id            = aws_security_group.this[each.value.sg].id
  ip_protocol                  = "tcp"
  from_port                    = each.value.port
  to_port                      = each.value.port
  referenced_security_group_id = aws_security_group.this[each.value.peer].id
  tags                         = merge(var.common_tags, { Name = each.key })
}

resource "aws_vpc_security_group_egress_rule" "sg" {
  for_each                     = local.egress_sg
  security_group_id            = aws_security_group.this[each.value.sg].id
  ip_protocol                  = "tcp"
  from_port                    = each.value.port
  to_port                      = each.value.port
  referenced_security_group_id = aws_security_group.this[each.value.peer].id
  tags                         = merge(var.common_tags, { Name = each.key })
}

resource "aws_vpc_security_group_egress_rule" "cidr" {
  for_each          = local.egress_cidr
  security_group_id = aws_security_group.this[each.value.sg].id
  ip_protocol       = "tcp"
  from_port         = each.value.port
  to_port           = each.value.port
  cidr_ipv4         = each.value.cidr
  tags              = merge(var.common_tags, { Name = each.key })
}

resource "aws_vpc_security_group_egress_rule" "app_s3" {
  security_group_id = aws_security_group.this["app"].id
  ip_protocol       = "tcp"
  from_port         = var.https_port
  to_port           = var.https_port
  prefix_list_id    = var.s3_prefix_list_id
  tags              = merge(var.common_tags, { Name = "app-to-s3" })
}

# DB/VPCEに新規egressルールを作成せず、Lambdaにingressを作成しない。
# SGはステートフルのため応答用ルールは不要。
