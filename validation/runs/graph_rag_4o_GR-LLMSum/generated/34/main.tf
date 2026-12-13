# Provider Configuration
provider "aws" {
  region = "us-east-1"
}

# S3 Bucket for Cache
resource "aws_s3_bucket" "codebuild_cache" {
  bucket = "codebuild-cache-example-${random_string.suffix.result}"
  acl    = "private"

  tags = {
    Name        = "CodeBuildCacheBucket"
    Environment = "Test"
  }
}

resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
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
      "s3:GetObject",
      "s3:PutObject",
      "s3:ListBucket"
    ]

    resources = [
      "arn:aws:logs:*:*:*",
      aws_s3_bucket.codebuild_cache.arn,
      "${aws_s3_bucket.codebuild_cache.arn}/*"
    ]
  }
}

resource "aws_iam_role_policy" "codebuild_policy" {
  role   = aws_iam_role.codebuild_role.id
  policy = data.aws_iam_policy_document.codebuild_policy.json
}

# AWS CodeBuild Project
resource "aws_codebuild_project" "example" {
  name          = "example-codebuild-project"
  description   = "An example CodeBuild project with GITHUB source, environment variables, and cache."
  service_role  = aws_iam_role.codebuild_role.arn
  build_timeout = 30

  # Artifacts Configuration
  artifacts {
    type = "NO_ARTIFACTS"
  }

  # Cache Configuration
  cache {
    type     = "S3"
    location = aws_s3_bucket.codebuild_cache.bucket
  }

  # Environment Configuration
  environment {
    compute_type                = "BUILD_GENERAL1_SMALL"
    image                       = "aws/codebuild/amazonlinux2-x86_64-standard:4.0"
    type                        = "LINUX_CONTAINER"
    image_pull_credentials_type = "CODEBUILD"

    environment_variable {
      name  = "EXAMPLE_VAR1"
      value = "example_value1"
    }

    environment_variable {
      name  = "EXAMPLE_VAR2"
      value = "example_value2"
    }
  }

  # Source Configuration
  source {
    type     = "GITHUB"
    location = "https://github.com/example/example-repo.git"

    git_submodules_config {
      fetch_submodules = true
    }
  }

  tags = {
    Environment = "Test"
    Project     = "CodeBuildExample"
  }
}