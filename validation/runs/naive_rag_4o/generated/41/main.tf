provider "aws" {
  region = "us-east-1"
}

# IAM Role for CodeBuild
resource "aws_iam_role" "codebuild_role" {
  name = "codebuild-example-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "codebuild.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# IAM Policy for CodeBuild Role
resource "aws_iam_policy" "codebuild_policy" {
  name        = "codebuild-example-policy"
  description = "Policy for CodeBuild to access necessary AWS services"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = [
          "s3:*",
          "logs:*",
          "codecommit:*",
          "cloudwatch:*"
        ]
        Resource = "*"
      }
    ]
  })
}

# Attach Policy to Role
resource "aws_iam_role_policy_attachment" "codebuild_role_attachment" {
  role       = aws_iam_role.codebuild_role.name
  policy_arn = aws_iam_policy.codebuild_policy.arn
}

# S3 Bucket for Artifacts
resource "aws_s3_bucket" "codebuild_artifacts" {
  bucket = "codebuild-example-artifacts-bucket"
  acl    = "private"
}

# CodeBuild Project
resource "aws_codebuild_project" "example" {
  name         = "example-codebuild-project"
  service_role = aws_iam_role.codebuild_role.arn

  # Primary Source
  source {
    type            = "GITHUB"
    location        = "https://github.com/example/repo.git"
    git_clone_depth = 1
  }

  # Secondary Sources
  secondary_sources {
    source_identifier = "secondary-source-1"
    type              = "GITHUB"
    location          = "https://github.com/example/secondary-repo-1.git"
  }

  secondary_sources {
    source_identifier = "secondary-source-2"
    type              = "GITHUB"
    location          = "https://github.com/example/secondary-repo-2.git"
  }

  # Artifacts
  artifacts {
    type = "S3"
    location = aws_s3_bucket.codebuild_artifacts.bucket
    packaging = "ZIP"
    path = "primary-artifacts"
  }

  # Secondary Artifacts
  secondary_artifacts {
    artifact_identifier = "secondary-artifact-1"
    type                = "S3"
    location            = aws_s3_bucket.codebuild_artifacts.bucket
    packaging           = "ZIP"
    path                = "secondary-artifacts-1"
  }

  secondary_artifacts {
    artifact_identifier = "secondary-artifact-2"
    type                = "S3"
    location            = aws_s3_bucket.codebuild_artifacts.bucket
    packaging           = "ZIP"
    path                = "secondary-artifacts-2"
  }

  # Environment Configuration
  environment {
    compute_type                = "BUILD_GENERAL1_SMALL"
    image                       = "aws/codebuild/standard:5.0"
    type                        = "LINUX_CONTAINER"
    environment_variable {
      name  = "ENV_VAR_1"
      value = "value1"
    }
    environment_variable {
      name  = "ENV_VAR_2"
      value = "value2"
    }
  }

  tags = {
    Environment = "Development"
    Project     = "CodeBuildExample"
  }
}