output "vpc_id" {
  value = aws_vpc.this.id
}

output "subnet_ids" {
  value = { for name, subnet in aws_subnet.this : name => subnet.id }
}

output "app_subnet_ids" {
  value = { for name, subnet in aws_subnet.this : name => subnet.id if var.subnets[name].role == "app" }
}

output "s3_prefix_list_id" {
  value = aws_vpc_endpoint.s3.prefix_list_id
}

output "nat_public_ips" {
  value = { for name, eip in aws_eip.nat : name => eip.public_ip }
}
