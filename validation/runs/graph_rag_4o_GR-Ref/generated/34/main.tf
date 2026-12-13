provider "aws" {
  region = "us-east-1"
}

# IAM Policy Document for CodeBuild Service Role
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
  name               = "codebuild-example-role"
  assume_role_policy = data.aws_iam_policy_document.codebuild_assume_role.json

  tags = {
    Environment = "Test"
  }
}

# IAM Policy for CodeBuild Role
data "aws_iam_policy_document" "codebuild_policy" {
  statement {
    effect = "Allow"

    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents",
      "s3:GetObject",
      "s3:PutObject",
      "s3:GetBucketLocation",
      "codebuild:BatchGetBuilds",
      "codebuild:StartBuild",
      "codebuild:StopBuild"
    ]

    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "codebuild_policy" {
  role   = aws_iam_role.codebuild_role.id
  policy = data.aws_iam_policy_document.codebuild_policy.json
}

# AWS CodeBuild Project
resource "aws_codebuild_project" "example" {
  name          = "example-codebuild-project"
  description   = "Example CodeBuild project with GITHUB source, environment variables, and cache"
  service_role  = aws_iam_role.codebuild_role.arn
  build_timeout = 5

  # Artifacts Configuration
  artifacts {
    type = "NO_ARTIFACTS"
  }

  # Cache Configuration
  cache {
    type  = "LOCAL"
    modes = ["LOCAL_DOCKER_LAYER_CACHE", "LOCAL_SOURCE_CACHE"]
  }

  # Environment Configuration
  environment {
    compute_type                = "BUILD_GENERAL1_SMALL"
    image                       = "aws/codebuild/amazonlinux2-x86_64-standard:4.0"
    type                        = "LINUX_CONTAINER"
    image_pull_credentials_type = "CODEBUILD"

    environment_variable {
      name  = "ENV_VAR_1"
      value = "value1"
    }

    environment_variable {
      name  = "ENV_VAR_2"
      value = "value2"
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
  }
}