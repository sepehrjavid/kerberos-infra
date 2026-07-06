# data "aws_ssm_parameter" "amazon_linux_2023" {
#   name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
# }

# resource "aws_instance" "spot" {
#   ami                    = data.aws_ssm_parameter.amazon_linux_2023.value
#   instance_type          = var.instance_type
#   subnet_id              = var.subnet_id
#   vpc_security_group_ids = var.security_group_ids

#   instance_market_options {
#     market_type = "spot"

#     spot_options {
#       instance_interruption_behavior = "terminate"
#       spot_instance_type             = "one-time"
#     }
#   }

#   metadata_options {
#     http_endpoint = "enabled"
#     http_tokens   = "required"
#   }

#   root_block_device {
#     volume_type           = "gp3"
#     volume_size           = 10
#     encrypted             = true
#     delete_on_termination = true
#   }

#   tags = {
#     Name = "kerberos-${var.environment}-spot"
#   }
# }
