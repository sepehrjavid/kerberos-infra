data "aws_caller_identity" "current" {}

locals {
  github_oidc_provider_url = "https://token.actions.githubusercontent.com"
  github_oidc_subject      = "repo:${var.github_repository}:ref:refs/heads/${var.github_branch}"
}

# This provider is created once per AWS account and allows AWS IAM to validate
# short-lived OpenID Connect tokens issued by GitHub Actions.
resource "aws_iam_openid_connect_provider" "github_actions" {
  url = local.github_oidc_provider_url

  client_id_list = [
    "sts.amazonaws.com",
  ]
}

# GitHub Actions assumes this role with a short-lived OIDC token. The subject
# condition limits access to one repository and one branch.
resource "aws_iam_role" "github_actions_ecr_push" {
  name        = "kerberos-${var.environment}-github-ecr-push"
  description = "Allows ${var.github_repository} GitHub Actions to push images to ECR"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "GitHubActionsOidc"
        Effect = "Allow"
        Principal = {
          Federated = aws_iam_openid_connect_provider.github_actions.arn
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
            "token.actions.githubusercontent.com:sub" = local.github_oidc_subject
          }
        }
      },
    ]
  })
}

resource "aws_ecr_repository" "kerberos" {
  name                 = var.ecr_repository_name
  image_tag_mutability = "MUTABLE"

  # image_scanning_configuration {
  #   scan_on_push = true
  # }

  encryption_configuration {
    encryption_type = "AES256"
  }
}

resource "aws_ecr_repository" "kerberos_echo" {
  name                 = var.ecr_repository_name_echo
  image_tag_mutability = "MUTABLE"

  # image_scanning_configuration {
  #   scan_on_push = true
  # }

  encryption_configuration {
    encryption_type = "AES256"
  }
}

# GetAuthorizationToken cannot be restricted to a repository ARN. The image
# upload permissions below are restricted to this repository only.
data "aws_iam_policy_document" "github_actions_ecr_push" {
  statement {
    sid       = "EcrAuthentication"
    effect    = "Allow"
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }

  statement {
    sid    = "PushImagesToKerberosRepository"
    effect = "Allow"
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:CompleteLayerUpload",
      "ecr:InitiateLayerUpload",
      "ecr:PutImage",
      "ecr:UploadLayerPart",
    ]
    resources = [aws_ecr_repository.kerberos.arn, aws_ecr_repository.kerberos_echo.arn]
  }
}

resource "aws_iam_role_policy" "github_actions_ecr_push" {
  name   = "ecr-push-${var.ecr_repository_name}"
  role   = aws_iam_role.github_actions_ecr_push.id
  policy = data.aws_iam_policy_document.github_actions_ecr_push.json
}

output "github_actions_ecr_role_arn" {
  description = "IAM role ARN used by GitHub Actions with OIDC"
  value       = aws_iam_role.github_actions_ecr_push.arn
}

output "ecr_repository_url" {
  description = "Full ECR repository URL used when tagging and pushing images"
  value       = aws_ecr_repository.kerberos.repository_url
}

output "aws_account_id" {
  description = "AWS account in which the ECR repository and IAM role are created"
  value       = data.aws_caller_identity.current.account_id
}
