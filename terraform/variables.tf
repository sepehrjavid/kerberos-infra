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


variable "ecr_repository_name_echo" {
  description = "Name of the private ECR repository that stores the echo image"
  type        = string
  default     = "kerberos/echo"
}
