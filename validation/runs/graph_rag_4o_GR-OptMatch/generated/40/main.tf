provider "aws" {
  region = "us-east-1"
}

# IAM Role for CodeBuild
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

resource "aws_iam_role" "codebuild_role" {
  name               = "codebuild-example-role"
  assume_role_policy = data.aws_iam_policy_document.codebuild_assume_role.json
}

data "aws_iam_policy_document" "codebuild_policy" {
  statement {
    effect = "Allow"

    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents",
      "s3:PutObject",
      "s3:GetObject",
      "s3:GetBucketLocation",
      "s3:ListBucket",
    ]

    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "codebuild_policy" {
  role   = aws_iam_role.codebuild_role.id
  policy = data.aws_iam_policy_document.codebuild_policy.json
}

# S3 Bucket for Build Artifacts
resource "aws_s3_bucket" "build_artifacts" {
  bucket = "codebuild-artifacts-example"
}

# CodeBuild Project
resource "aws_codebuild_project" "example" {
  name          = "example-codebuild-project"
  description   = "An example CodeBuild project with build batch configuration"
  service_role  = aws_iam_role.codebuild_role.arn
  build_timeout = 30

  # Artifacts configuration
  artifacts {
    type     = "S3"
    location = aws_s3_bucket.build_artifacts.bucket
  }

  # Environment configuration
  environment {
    compute_type                = "BUILD_GENERAL1_SMALL"
    image                       = "aws/codebuild/amazonlinux2-x86_64-standard:4.0"
    type                        = "LINUX_CONTAINER"
    image_pull_credentials_type = "CODEBUILD"

    environment_variable {
      name  = "EXAMPLE_ENV_VAR"
      value = "example_value"
    }
  }

  # Source configuration
  source {
    type     = "GITHUB"
    location = "https://github.com/example/example-repo.git"
  }

  # Build batch configuration
  build_batch_config {
    service_role = aws_iam_role.codebuild_role.arn

    combine_artifacts = true
    timeout_in_mins   = 60

    restrictions {
      maximum_builds_allowed = 5
    }
  }

  tags = {
    Environment = "Development"
  }
}