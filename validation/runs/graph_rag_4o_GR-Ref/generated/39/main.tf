provider "aws" {
  region = "us-east-1"
}

# IAM Role for CodeBuild
data "aws_iam_policy_document" "codebuild_assume_role_policy" {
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
  assume_role_policy = data.aws_iam_policy_document.codebuild_assume_role_policy.json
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
      "s3:ListBucket"
    ]

    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "codebuild_policy" {
  role   = aws_iam_role.codebuild_role.id
  policy = data.aws_iam_policy_document.codebuild_policy.json
}

# S3 Bucket for Artifacts
resource "aws_s3_bucket" "codebuild_artifacts" {
  bucket = "codebuild-artifacts-example"
  acl    = "private"
}

# CodeBuild Project
resource "aws_codebuild_project" "example" {
  name          = "example-codebuild-project"
  description   = "An example CodeBuild project with secondary artifacts"
  service_role  = aws_iam_role.codebuild_role.arn
  build_timeout = 5

  # Primary Artifact
  artifacts {
    type     = "S3"
    location = aws_s3_bucket.codebuild_artifacts.bucket
    name     = "primary-artifact.zip"
    path     = "primary"
  }

  # Secondary Artifact
  secondary_artifacts {
    artifact_identifier = "secondary-artifact"
    type                = "S3"
    location            = aws_s3_bucket.codebuild_artifacts.bucket
    name                = "secondary-artifact.zip"
    path                = "secondary"
  }

  # Environment Configuration
  environment {
    compute_type = "BUILD_GENERAL1_SMALL"
    image        = "aws/codebuild/amazonlinux2-x86_64-standard:4.0"
    type         = "LINUX_CONTAINER"

    environment_variable {
      name  = "ENV_VAR_1"
      value = "value1"
    }
  }

  # Source Configuration
  source {
    type     = "GITHUB"
    location = "https://github.com/example/example-repo.git"
  }

  tags = {
    Environment = "Development"
  }
}