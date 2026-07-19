resource "aws_ecs_cluster" "kerberos" {
  count = var.save_cost ? 0 : 1

  name = "kerberos-${var.environment}"

  setting {
    name  = "containerInsights"
    value = var.ecs_container_insights_enabled ? "enabled" : "disabled"
  }
}

resource "aws_ecs_cluster_capacity_providers" "kerberos" {
  count = var.save_cost ? 0 : 1

  cluster_name = aws_ecs_cluster.kerberos[0].name

  capacity_providers = [
    "FARGATE",
    "FARGATE_SPOT",
  ]

  default_capacity_provider_strategy {
    capacity_provider = "FARGATE"
    weight            = 1
  }
}

resource "aws_cloudwatch_log_group" "app" {
  count = var.save_cost ? 0 : 1

  name              = "/ecs/kerberos-${var.environment}"
  retention_in_days = 14
}

resource "aws_iam_role" "ecs_task_execution" {
  name        = "kerberos-${var.environment}-ecs-task-execution"
  description = "Allows ECS to pull images and publish container logs"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ecs_task_execution" {
  role       = aws_iam_role.ecs_task_execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

resource "aws_security_group" "ecs_tasks" {
  count = var.save_cost ? 0 : 1

  name        = "kerberos-${var.environment}-ecs-tasks"
  description = "Allows ALB traffic to ECS tasks"
  vpc_id      = aws_vpc.main[0].id

  ingress {
    description     = "Application traffic from ALB"
    from_port       = var.app_container_port
    to_port         = var.app_container_port
    protocol        = "tcp"
    security_groups = [aws_security_group.alb[0].id]
  }

  egress {
    description = "All outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "kerberos-${var.environment}-ecs-tasks"
  }
}

resource "aws_ecs_task_definition" "app" {
  count = var.save_cost ? 0 : 1

  family                   = "kerberos-${var.environment}"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = 256
  memory                   = 512
  execution_role_arn       = aws_iam_role.ecs_task_execution.arn

  container_definitions = jsonencode([
    {
      name      = "kerberos"
      image     = var.app_image
      essential = true

      command = [
        "--config",
        "/poc.json"
      ]

      portMappings = [
        {
          containerPort = 30001
          protocol      = "tcp"
        },
        {
          containerPort = 30000
          protocol      = "tcp"
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = aws_cloudwatch_log_group.app[0].name
          awslogs-region        = var.aws_region
          awslogs-stream-prefix = "kerberos"
        }
      }
    },
  ])
}

resource "aws_ecs_service" "app" {
  count = var.save_cost ? 0 : 1

  name            = "kerberos-${var.environment}"
  cluster         = aws_ecs_cluster.kerberos[0].id
  task_definition = aws_ecs_task_definition.app[0].arn
  desired_count   = var.app_desired_count

  deployment_minimum_healthy_percent = 100
  deployment_maximum_percent         = 200

  capacity_provider_strategy {
    capacity_provider = "FARGATE"
    weight            = 1
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.app[0].arn
    container_name   = "kerberos"
    container_port   = 30000
  }

  network_configuration {
    subnets          = values(aws_subnet.private)[*].id
    security_groups  = [aws_security_group.ecs_tasks[0].id]
    assign_public_ip = false
  }

  depends_on = [
    aws_ecs_cluster_capacity_providers.kerberos,
    aws_iam_role_policy_attachment.ecs_task_execution,
    aws_lb_listener.http,
  ]
}

resource "aws_appautoscaling_target" "ecs_service" {
  count = var.save_cost ? 0 : 1

  max_capacity       = var.app_max_capacity
  min_capacity       = var.app_min_capacity
  resource_id        = "service/${aws_ecs_cluster.kerberos[0].name}/${aws_ecs_service.app[0].name}"
  scalable_dimension = "ecs:service:DesiredCount"
  service_namespace  = "ecs"
}

resource "aws_appautoscaling_policy" "ecs_service_cpu" {
  count = var.save_cost ? 0 : 1

  name               = "kerberos-${var.environment}-cpu"
  policy_type        = "TargetTrackingScaling"
  resource_id        = aws_appautoscaling_target.ecs_service[0].resource_id
  scalable_dimension = aws_appautoscaling_target.ecs_service[0].scalable_dimension
  service_namespace  = aws_appautoscaling_target.ecs_service[0].service_namespace

  target_tracking_scaling_policy_configuration {
    target_value = 60

    predefined_metric_specification {
      predefined_metric_type = "ECSServiceAverageCPUUtilization"
    }
  }
}
