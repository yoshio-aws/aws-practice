output "vpc_id" {
  value = module.network.vpc_id
}

output "subnet_ids" {
  value = module.network.subnet_ids
}

output "security_group_ids" {
  value = module.security.security_group_ids
}

# apply後、決済代行会社へ事前登録するIPを確認するための出力。
output "nat_public_ips" {
  value = module.network.nat_public_ips
}
