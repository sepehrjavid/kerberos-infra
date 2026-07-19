variable "aws_region" {
  description = "AWS region in which to create the instance"
  type        = string
  default     = "eu-north-1"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}

variable "subnet_id" {
  description = "Subnet in which to create the instance"
  type        = string
}

variable "security_group_ids" {
  description = "Security groups attached to the instance"
  type        = list(string)
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "github_repository" {
  description = "GitHub repository allowed to assume the ECR push role, in owner/name format"
  type        = string
  default     = "sepehrjavid/kerberos-infra"

  validation {
    condition     = can(regex("^[^/]+/[^/]+$", var.github_repository))
    error_message = "github_repository must use the owner/repository format."
  }
}

variable "github_branch" {
  description = "Git branch allowed to assume the ECR push role"
  type        = string
  default     = "main"
}

variable "ecr_repository_name" {
  description = "Name of the private ECR repository that stores application images"
  type        = string
  default     = "kerberos"
}

variable "ecs_container_insights_enabled" {
  description = "Whether to enable CloudWatch Container Insights for the ECS cluster"
  type        = bool
  default     = true
}

variable "save_cost" {
  description = "When true, skip public serving resources such as the ALB, ECS service, and service autoscaling"
  type        = bool
  default     = false
}

variable "ecr_repository_name_echo" {
  description = "Name of the private ECR repository that stores the echo image"
  type        = string
  default     = "kerberos/echo"
}

variable "vpc_cidr_block" {
  description = "CIDR block for the VPC that hosts the load balancer and ECS tasks"
  type        = string
  default     = "10.0.0.0/16"
}

variable "app_image" {
  description = "Container image URI for the ECS task"
  type        = string
  default     = "985823270467.dkr.ecr.eu-north-1.amazonaws.com/kerberos:latest"
}

variable "app_container_port" {
  description = "Port exposed by the application container"
  type        = number
  default     = 30000
}

variable "app_health_check_path" {
  description = "HTTP path the ALB uses to check task health"
  type        = string
  default     = "/"
}

variable "app_desired_count" {
  description = "Initial number of ECS tasks to run"
  type        = number
  default     = 2
}

variable "app_min_capacity" {
  description = "Minimum number of ECS tasks kept running by autoscaling"
  type        = number
  default     = 2
}

variable "app_max_capacity" {
  description = "Maximum number of ECS tasks allowed by autoscaling"
  type        = number
  default     = 6
}
