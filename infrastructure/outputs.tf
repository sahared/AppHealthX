# output "ec2_instance_public_ip" {
#   description = "The public IP of the EC2 instance"
#   value       = aws_instance.webapp_instance.public_ip
# }
#
# output "ec2_instance_id" {
#   description = "The ID of the EC2 instance"
#   value       = aws_instance.webapp_instance.id
# }
#
# output "app_url" {
#   description = "URL to access the application"
#   value       = "http://${aws_instance.webapp_instance.public_ip}:${var.app_port}"
# }

output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id
}

output "subnet_id" {
  description = "ID of the subnet"
  value       = aws_subnet.public_subnet.id
}

output "rds_endpoint" {
  value       = aws_db_instance.postgres_db.address
  description = "The RDS instance endpoint"
}

output "s3_bucket_name" {
  value       = aws_s3_bucket.app_bucket.bucket
  description = "The name of the S3 bucket"
}

output "load_balancer_dns" {
  description = "The DNS name of the load balancer"
  value       = aws_lb.webapp_lb.dns_name
}

output "autoscaling_group_name" {
  description = "The name of the auto scaling group"
  value       = aws_autoscaling_group.webapp_asg.name
}

output "route53_record" {
  description = "The Route53 DNS record"
  value       = aws_route53_record.webapp_dns.fqdn
}