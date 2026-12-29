# resource "aws_instance" "webapp_instance" {
#   ami                    = var.ami_id
#   instance_type          = "t2.micro"
#   subnet_id              = aws_subnet.public_subnet.id
#   vpc_security_group_ids = [aws_security_group.webapp_sg.id]
#
#   # Add IAM instance profile for S3 access and CloudWatch
#   iam_instance_profile = aws_iam_instance_profile.ec2_s3_profile.name
#
#   root_block_device {
#     volume_size           = 25
#     volume_type           = "gp2"
#     delete_on_termination = true
#   }
#
#   # User data with template file - now includes CloudWatch setup
#   user_data = templatefile("${path.module}/user_data.sh", {
#     db_host     = aws_db_instance.postgres_db.address,
#     db_password = var.db_password,
#     s3_bucket   = aws_s3_bucket.app_bucket.bucket
#   })
#
#   tags = {
#     Name = "WebApp EC2 Instance"
#   }
#
#   # CloudWatch log groups for application logs
#   provisioner "local-exec" {
#     command = <<EOF
#       aws logs create-log-group --log-group-name webapp-application-logs --region ${var.aws_region}
#       aws logs create-log-group --log-group-name webapp-api-logs --region ${var.aws_region}
#       aws logs put-retention-policy --log-group-name webapp-application-logs --retention-in-days 14 --region ${var.aws_region}
#       aws logs put-retention-policy --log-group-name webapp-api-logs --retention-in-days 14 --region ${var.aws_region}
#     EOF
#   }
# }