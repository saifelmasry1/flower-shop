# ECR repositories for the project
# - frontend image
# - backend image
# - custom Jenkins image used on the Bastion host

resource "aws_ecr_repository" "frontend" {
  name                 = var.ecr_repo_frontend_name
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }
}

resource "aws_ecr_repository" "backend" {
  name                 = var.ecr_repo_backend_name
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }
}

resource "aws_ecr_repository" "jenkins" {
  name                 = var.ecr_repo_jenkins_name
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }
}

# Keep the repo from growing forever (simple lifecycle policy)
locals {
  ecr_lifecycle_keep_last = {
    rules = [{
      rulePriority = 1
      description  = "Keep last 30 images"
      selection = {
        tagStatus   = "any"
        countType   = "imageCountMoreThan"
        countNumber = 30
      }
      action = { type = "expire" }
    }]
  }
}

resource "aws_ecr_lifecycle_policy" "frontend" {
  repository = aws_ecr_repository.frontend.name
  policy     = jsonencode(local.ecr_lifecycle_keep_last)
}

resource "aws_ecr_lifecycle_policy" "backend" {
  repository = aws_ecr_repository.backend.name
  policy     = jsonencode(local.ecr_lifecycle_keep_last)
}

resource "aws_ecr_lifecycle_policy" "jenkins" {
  repository = aws_ecr_repository.jenkins.name
  policy     = jsonencode(local.ecr_lifecycle_keep_last)
}
