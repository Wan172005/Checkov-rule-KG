provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "codebuild_role" {
  name = "codebuild-example-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action    = "sts:AssumeRole",
        Effect    = "Allow",
        Principal = {
          Service = "codebuild.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_policy" "codebuild_policy" {
  name        = "codebuild-example-policy"
  description = "Policy for CodeBuild to access AWS services"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "s3:GetObject",
          "s3:PutObject",
          "s3:GetBucketLocation",
          "codecommit:GitPull"
        ],
        Effect   = "Allow",
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "codebuild_policy_attachment" {
  role       = aws_iam_role.codebuild_role.name
  policy_arn = aws_iam_policy.codebuild_policy.arn
}

resource "aws_codebuild_project" "example_project" {
  name         = "example-codebuild-project"
  service_role = aws_iam_role.codebuild_role.arn

  source {
    type      = "GITHUB"
    location  = "https://github.com/example-user/example-repo.git"
    buildspec = "buildspec.yml"
  }

  secondary_sources {
    type      = "GITHUB"
    location  = "https://github.com/example-user/secondary-repo.git"

    auth {
      type     = "CODECONNECTIONS"
      resource = "arn:aws:codestar-connections:us-east-1:123456789012:connection/example-connection-id"
    }

    git_submodules_config {
      fetch_submodules = true
    }
  }

  environment {
    compute_type                = "BUILD_GENERAL1_SMALL"
    image                       = "aws/codebuild/standard:5.0"
    type                        = "LINUX_CONTAINER"
    privileged_mode             = false
  }

  artifacts {
    type = "NO_ARTIFACTS"
  }

  tags = {
    Environment = "Development"
    Project     = "CodeBuildExample"
  }
}