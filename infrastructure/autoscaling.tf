# Launch template for Auto Scaling Group
resource "aws_launch_template" "webapp_lt" {
  name          = "csye6225_asg"
  image_id      = var.ami_id
  instance_type = var.instance_type
  key_name      = var.key_name

  iam_instance_profile {
    name = aws_iam_instance_profile.ec2_s3_profile.name
  }

  network_interfaces {
    associate_public_ip_address = true
    security_groups             = [aws_security_group.webapp_sg.id]
  }

  # Add encrypted EBS volume configuration
  block_device_mappings {
    device_name = "/dev/sda1"

    ebs {
      volume_size           = 25
      volume_type           = "gp2"
      delete_on_termination = true
      encrypted             = true
      kms_key_id            = aws_kms_key.ec2_key.arn
    }
  }

  # Updated user data to use Secrets Manager instead of directly passing password
  user_data = base64encode(templatefile("${path.module}/user_data.sh", {
    app_tag     = var.app_tag,
    aws_region  = var.aws_region,
    s3_bucket   = aws_s3_bucket.app_bucket.bucket
    secret_name = "${var.app_tag}-db-credentials-${local.timestamp}"
  }))

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = var.instance_name_tag
    }
  }

  depends_on = [aws_kms_key.ec2_key]
}

# Auto Scaling Group - No changes needed here
resource "aws_autoscaling_group" "webapp_asg" {
  name                = var.asg_name
  min_size            = var.asg_min_size
  max_size            = var.asg_max_size
  desired_capacity    = var.asg_desired_capacity
  default_cooldown    = var.asg_cooldown
  vpc_zone_identifier = [aws_subnet.public_subnet.id, aws_subnet.public_subnet2.id]

  launch_template {
    id      = aws_launch_template.webapp_lt.id
    version = "$Latest"
  }

  target_group_arns = [aws_lb_target_group.webapp_tg.arn]

  tag {
    key                 = "Name"
    value               = var.instance_name_tag
    propagate_at_launch = true
  }

  tag {
    key                 = "Application"
    value               = var.app_tag
    propagate_at_launch = true
  }
}

# Scale up policy - CPU High - No changes needed
resource "aws_autoscaling_policy" "scale_up" {
  name                   = "${var.asg_name}-scale-up"
  scaling_adjustment     = var.scale_up_adjustment
  adjustment_type        = "ChangeInCapacity"
  cooldown               = var.policy_cooldown
  autoscaling_group_name = aws_autoscaling_group.webapp_asg.name
}

# Scale down policy - CPU Low - No changes needed
resource "aws_autoscaling_policy" "scale_down" {
  name                   = "${var.asg_name}-scale-down"
  scaling_adjustment     = var.scale_down_adjustment
  adjustment_type        = "ChangeInCapacity"
  cooldown               = var.policy_cooldown
  autoscaling_group_name = aws_autoscaling_group.webapp_asg.name
}

# CloudWatch Alarm for high CPU utilization - No changes needed
resource "aws_cloudwatch_metric_alarm" "cpu_high" {
  alarm_name          = "${var.asg_name}-cpu-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = var.alarm_evaluation_periods
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = var.alarm_period
  statistic           = "Average"
  threshold           = var.scale_up_threshold
  alarm_description   = "Scale up if CPU utilization is above ${var.scale_up_threshold}% for ${var.alarm_evaluation_periods} consecutive periods"
  alarm_actions       = [aws_autoscaling_policy.scale_up.arn]

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.webapp_asg.name
  }
}

# CloudWatch Alarm for low CPU utilization - No changes needed
resource "aws_cloudwatch_metric_alarm" "cpu_low" {
  alarm_name          = "${var.asg_name}-cpu-low"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = var.alarm_evaluation_periods
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = var.alarm_period
  statistic           = "Average"
  threshold           = var.scale_down_threshold
  alarm_description   = "Scale down if CPU utilization is below ${var.scale_down_threshold}% for ${var.alarm_evaluation_periods} consecutive periods"
  alarm_actions       = [aws_autoscaling_policy.scale_down.arn]

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.webapp_asg.name
  }
}