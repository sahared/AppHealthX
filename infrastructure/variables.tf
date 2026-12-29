variable "aws_profile" {
  description = "AWS CLI profile name (e.g., dev or demo)"
  type        = string
  default     = ""
}

variable "aws_access_key" {
  description = "AWS access key for authentication"
  type        = string
}

variable "aws_secret_key" {
  description = "AWS secret key for authentication"
  type        = string
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Deployment environment (dev or demo)"
  type        = string
  default     = "dev"
}

variable "ami_id" {
  description = "The AMI ID of the custom image created by Packer"
  type        = string
  default     = "ami-00f641b17d648ff8a"
}

variable "key_name" {
  description = "The name of the EC2 key pair"
  type        = string
  default     = "dev-webapp-key"
}

variable "domain_name" {
  description = "The domain name for the application"
  type        = string
  #   default     = "dev.adityapimpalkar.me."
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "instance_name_tag" {
  description = "Name tag for EC2 instances"
  type        = string
}

variable "asg_name" {
  description = "Name for the Auto Scaling Group"
  type        = string
}

variable "asg_min_size" {
  description = "Minimum size for the Auto Scaling Group"
  type        = number
}

variable "asg_max_size" {
  description = "Maximum size for the Auto Scaling Group"
  type        = number
}

variable "asg_desired_capacity" {
  description = "Desired capacity for the Auto Scaling Group"
  type        = number
}

variable "asg_cooldown" {
  description = "Cooldown period for Auto Scaling Group in seconds"
  type        = number
}

variable "scale_up_adjustment" {
  description = "Number of instances to add when scaling up"
  type        = number
}

variable "scale_down_adjustment" {
  description = "Number of instances to remove when scaling down"
  type        = number
}

variable "policy_cooldown" {
  description = "Cooldown period for scaling policies in seconds"
  type        = number
}

variable "alarm_evaluation_periods" {
  description = "Number of periods to evaluate for alarms"
  type        = number
}

variable "alarm_period" {
  description = "Period in seconds for alarm evaluation"
  type        = number
}

variable "scale_up_threshold" {
  description = "CPU utilization threshold for scaling up"
  type        = number
}

variable "scale_down_threshold" {
  description = "CPU utilization threshold for scaling down"
  type        = number
}

variable "app_tag" {
  description = "Application tag for resources"
  type        = string
}

variable "app_port" {
  description = "Port on which the application runs"
  type        = number
  default     = 8080 # Default port for the application
}

variable "db_host" {
  description = "RDS instance endpoint"
  type        = string
  default     = null
}

variable "kms_key_rotation_days" {
  description = "Number of days for KMS key rotation"
  type        = number
  default     = 90
}