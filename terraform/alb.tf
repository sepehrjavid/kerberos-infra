resource "aws_security_group" "alb" {
  count = var.save_cost ? 0 : 1

  name        = "kerberos-${var.environment}-alb"
  description = "Allows public HTTP traffic to the application load balancer"
  vpc_id      = aws_vpc.main[0].id

  ingress {
    description = "Public HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "All outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "kerberos-${var.environment}-alb"
  }
}

resource "aws_lb" "app" {
  count = var.save_cost ? 0 : 1

  name               = "kerberos-${var.environment}"
  load_balancer_type = "application"
  internal           = false
  security_groups    = [aws_security_group.alb[0].id]
  subnets            = values(aws_subnet.public)[*].id

  tags = {
    Name = "kerberos-${var.environment}"
  }
}

resource "aws_lb_target_group" "app" {
  count = var.save_cost ? 0 : 1

  name        = "kerberos-${var.environment}"
  port        = var.app_container_port
  protocol    = "HTTP"
  target_type = "ip"
  vpc_id      = aws_vpc.main[0].id

  health_check {
    enabled             = true
    path                = "/gw/health"
    healthy_threshold   = 2
    unhealthy_threshold = 3
    matcher             = "200-399"
  }
}

resource "aws_lb_listener" "http" {
  count = var.save_cost ? 0 : 1

  load_balancer_arn = aws_lb.app[0].arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app[0].arn
  }
}
