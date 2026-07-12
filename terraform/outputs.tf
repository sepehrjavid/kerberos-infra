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
  value       = aws_ecs_cluster.kerberos.name
}

output "ecs_cluster_arn" {
  description = "ARN of the ECS cluster that will run Fargate workloads"
  value       = aws_ecs_cluster.kerberos.arn
}
