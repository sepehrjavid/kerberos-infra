# output "instance_id" {
#   value = aws_instance.spot.id
# }

# output "private_ip" {
#   value = aws_instance.spot.private_ip
# }

# output "availability_zone" {
#   value = aws_instance.spot.availability_zone
# }

output "ecs_cluster_name" {
  description = "Name of the ECS cluster that will run Fargate workloads"
  value       = var.save_cost ? null : aws_ecs_cluster.kerberos[0].name
}

output "ecs_cluster_arn" {
  description = "ARN of the ECS cluster that will run Fargate workloads"
  value       = var.save_cost ? null : aws_ecs_cluster.kerberos[0].arn
}

output "alb_dns_name" {
  description = "Public DNS name of the application load balancer"
  value       = var.save_cost ? null : aws_lb.app[0].dns_name
}

output "ecs_service_name" {
  description = "Name of the ECS service running the application tasks"
  value       = var.save_cost ? null : aws_ecs_service.app[0].name
}

output "vpc_id" {
  description = "VPC that hosts the load balancer and ECS service"
  value       = var.save_cost ? null : aws_vpc.main[0].id
}

output "public_subnet_ids" {
  description = "Public subnets used by the application load balancer"
  value       = values(aws_subnet.public)[*].id
}

output "private_subnet_ids" {
  description = "Private subnets used by the ECS tasks"
  value       = values(aws_subnet.private)[*].id
}
