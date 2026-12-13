provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "codebuild_role" {
  name = "example_codebuild_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Principal = {
          Service = "codebuild.amazonaws.com"
        }
        Effect = "Allow"
        Sid    = "
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "codebuild_policy_attachment" {
  role       = aws_iam_role.codebuild_role.name
  policy_arn = "arn:aws:policy/AWSCodeBuildAdminAccess"
}

resource "aws_codebuild_project" "example" {
  name          = "example-codebuild-project"
  description   = "Example AWS CodeBuild project"
  build_timeout = 5

  environment {
    compute_type                = "BUILD_GENERAL1_SMALL"
    image                       = "aws/codebuild/standard:5.0"
    type                        = "LINUX_CONTAINER"
    environment_variable {
      name  = "ENV_VAR_ONE"
      value = "value1"
    }
    environment_variable {
      name  = "ENV_VAR_TWO"
      value = "value2"
    }
    privileged_mode = true
  }

  source {
    type      = "GITHUB"
    location  = "https://github.com/example/repo.git"
    buildspec = "buildspec.yml"
  }

  cache {
    paths = ["node_modules/**", "**/*.jar", "**/*.war", "**/*.zip"]
  }

  service_role = aws_iam_role.codebuild_role.arn
}