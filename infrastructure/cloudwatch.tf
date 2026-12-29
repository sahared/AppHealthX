# CloudWatch Resources for Application Monitoring

# CloudWatch Log Groups for application logs
resource "aws_cloudwatch_log_group" "application_logs" {
  name              = "webapp-application-logs"
  retention_in_days = 14

  tags = {
    Name        = "webapp-application-logs"
    Application = "webapp"
  }
}

# CloudWatch Log Group for API logs
resource "aws_cloudwatch_log_group" "api_logs" {
  name              = "webapp-api-logs"
  retention_in_days = 14

  tags = {
    Name        = "webapp-api-logs"
    Application = "webapp"
  }
}

# CloudWatch Dashboard for application metrics
resource "aws_cloudwatch_dashboard" "webapp_dashboard" {
  dashboard_name = "webapp-dashboard"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6
        properties = {
          metrics = [
            ["CustomApplicationMetrics", "webapp.api.post_v1_file.time", { "stat" : "Average" }],
            ["CustomApplicationMetrics", "webapp.api.get_v1_file_id.time", { "stat" : "Average" }],
            ["CustomApplicationMetrics", "webapp.api.delete_v1_file_id.time", { "stat" : "Average" }]
          ]
          view    = "timeSeries"
          stacked = false
          region  = var.aws_region
          title   = "API Response Times (ms)"
          period  = 300
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 12
        height = 6
        properties = {
          metrics = [
            ["CustomApplicationMetrics", "webapp.database.find_file_by_id.time", { "stat" : "Average" }],
            ["CustomApplicationMetrics", "webapp.database.create_file.time", { "stat" : "Average" }],
            ["CustomApplicationMetrics", "webapp.database.delete_file.time", { "stat" : "Average" }]
          ]
          view    = "timeSeries"
          stacked = false
          region  = var.aws_region
          title   = "Database Operation Times (ms)"
          period  = 300
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 6
        width  = 12
        height = 6
        properties = {
          metrics = [
            ["CustomApplicationMetrics", "webapp.s3.put_object.time", { "stat" : "Average" }],
            ["CustomApplicationMetrics", "webapp.s3.delete_object.time", { "stat" : "Average" }]
          ]
          view    = "timeSeries"
          stacked = false
          region  = var.aws_region
          title   = "S3 Operation Times (ms)"
          period  = 300
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 6
        width  = 12
        height = 6
        properties = {
          metrics = [
            ["CustomApplicationMetrics", "webapp.api.post_v1_file", { "stat" : "Sum" }],
            ["CustomApplicationMetrics", "webapp.api.get_v1_file_id", { "stat" : "Sum" }],
            ["CustomApplicationMetrics", "webapp.api.delete_v1_file_id", { "stat" : "Sum" }]
          ]
          view    = "timeSeries"
          stacked = false
          region  = var.aws_region
          title   = "API Call Count"
          period  = 300
        }
      },
      {
        type   = "log"
        x      = 0
        y      = 12
        width  = 24
        height = 6
        properties = {
          query  = "SOURCE 'webapp-application-logs' | fields @timestamp, @message\n| sort @timestamp desc\n| limit 20"
          region = var.aws_region
          title  = "Recent Application Logs"
          view   = "table"
        }
      },
      {
        type   = "log"
        x      = 0
        y      = 18
        width  = 24
        height = 6
        properties = {
          query  = "SOURCE 'webapp-api-logs' | fields @timestamp, @message\n| sort @timestamp desc\n| limit 20"
          region = var.aws_region
          title  = "Recent API Logs"
          view   = "table"
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 24
        width  = 12
        height = 6
        properties = {
          metrics = [
            ["AWS/EC2", "CPUUtilization", "AutoScalingGroupName", "${aws_autoscaling_group.webapp_asg.name}", { "stat" : "Average" }]
          ]
          view    = "timeSeries"
          stacked = false
          region  = var.aws_region
          title   = "EC2 CPU Utilization"
          period  = 300
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 24
        width  = 12
        height = 6
        properties = {
          metrics = [
            ["AWS/EC2", "NetworkIn", "AutoScalingGroupName", "${aws_autoscaling_group.webapp_asg.name}", { "stat" : "Average" }],
            ["AWS/EC2", "NetworkOut", "AutoScalingGroupName", "${aws_autoscaling_group.webapp_asg.name}", { "stat" : "Average" }]
          ]
          view    = "timeSeries"
          stacked = false
          region  = var.aws_region
          title   = "EC2 Network Traffic"
          period  = 300
        }
      }
    ]
  })
}

# CloudWatch Alarms for monitoring application health
resource "aws_cloudwatch_metric_alarm" "api_error_rate_alarm" {
  alarm_name          = "webapp-high-error-rate"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "webapp.api.*.5xx"
  namespace           = "CustomApplicationMetrics"
  period              = 60
  statistic           = "Sum"
  threshold           = 5
  alarm_description   = "This alarm monitors for a high rate of 5XX errors"

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.webapp_asg.name
  }

  alarm_actions = [aws_autoscaling_policy.scale_up.arn]
}

resource "aws_cloudwatch_metric_alarm" "api_latency_alarm" {
  alarm_name          = "webapp-high-api-latency"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 3
  metric_name         = "webapp.api.*.time"
  namespace           = "CustomApplicationMetrics"
  period              = 60
  statistic           = "Average"
  threshold           = 1000 # 1000ms = 1s
  alarm_description   = "This alarm monitors for high API response times"

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.webapp_asg.name
  }

  alarm_actions = [aws_autoscaling_policy.scale_up.arn]
}