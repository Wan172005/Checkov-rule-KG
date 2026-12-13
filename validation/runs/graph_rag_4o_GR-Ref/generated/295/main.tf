provider "aws" {
  region = "us-east-1"
}

# S3 Bucket to store autograder results
resource "aws_s3_bucket" "autograder_results" {
  bucket = "cs-class-autograder-results"
  acl    = "private"

  tags = {
    Name        = "AutograderResults"
    Environment = "CSClass"
  }
}

# IAM Policy Document for CodeBuild to assume the role
data "aws_iam_policy_document" "codebuild_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["codebuild.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

# IAM Role for CodeBuild
resource "aws_iam_role" "codebuild_role" {
  name               = "codebuild-autograder-role"
  assume_role_policy = data.aws_iam_policy_document.codebuild_assume_role.json

  tags = {
    Name        = "CodeBuildRole"
    Environment = "CSClass"
  }
}

# IAM Policy for CodeBuild to access S3 and CloudWatch
data "aws_iam_policy_document" "codebuild_policy" {
  statement {
    effect = "Allow"

    actions = [
      "s3:PutObject",
      "s3:GetObject",
      "s3:ListBucket"
    ]

    resources = [
      aws_s3_bucket.autograder_results.arn,
      "${aws_s3_bucket.autograder_results.arn}/*"
    ]
  }

  statement {
    effect = "Allow"

    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]

    resources = ["*"]
  }
}

# Attach the policy to the IAM Role
resource "aws_iam_role_policy" "codebuild_policy" {
  role   = aws_iam_role.codebuild_role.id
  policy = data.aws_iam_policy_document.codebuild_policy.json
}

# CodeBuild Project for the autograder
resource "aws_codebuild_project" "autograder" {
  name          = "cs-class-autograder"
  description   = "CodeBuild project for CS class autograder"
  service_role  = aws_iam_role.codebuild_role.arn
  build_timeout = 10

  # Artifacts configuration (results stored in S3)
  artifacts {
    type     = "S3"
    location = aws_s3_bucket.autograder_results.bucket
    name     = "autograder-results"
    packaging = "ZIP"
  }

  # Build environment configuration
  environment {
    compute_type = "BUILD_GENERAL1_SMALL"
    image        = "aws/codebuild/amazonlinux2-x86_64-standard:4.0"
    type         = "LINUX_CONTAINER"

    environment_variable {
      name  = "GITHUB_TOKEN"
      value = "your-github-token" # Replace with a secure method to provide the token
      type  = "PLAINTEXT"
    }
  }

  # Source configuration (GitHub repository)
  source {
    type     = "GITHUB"
    location = "https://github.com/your-org/your-repo.git" # Replace with your GitHub repo URL

    git_submodules_config {
      fetch_submodules = true
    }
  }

  # Logs configuration
  logs_config {
    cloudwatch_logs {
      group_name  = "autograder-logs"
      stream_name = "build-logs"
    }
  }

  tags = {
    Name        = "AutograderProject"
    Environment = "CSClass"
  }
}