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
      "s3:*",
      "codebuild:*"
    ]

    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "codebuild_policy" {
  role   = aws_iam_role.codebuild_role.id
  policy = data.aws_iam_policy_document.codebuild_policy.json
}

# S3 Bucket for Artifacts
resource "aws_s3_bucket" "artifacts_bucket" {
  bucket = "codebuild-artifacts-example-bucket"
}

# CodeBuild Project
resource "aws_codebuild_project" "example" {
  name          = "example-codebuild-project"
  description   = "An example CodeBuild project with secondary sources and artifacts"
  service_role  = aws_iam_role.codebuild_role.arn
  build_timeout = 30

  # Primary Artifacts
  artifacts {
    type     = "S3"
    location = aws_s3_bucket.artifacts_bucket.bucket
    path     = "primary-artifacts/"
  }

  # Secondary Artifacts
  secondary_artifacts {
    artifact_identifier = "secondary-artifact-1"
    type                = "S3"
    location            = aws_s3_bucket.artifacts_bucket.bucket
    path                = "secondary-artifacts-1/"
  }

  secondary_artifacts {
    artifact_identifier = "secondary-artifact-2"
    type                = "S3"
    location            = aws_s3_bucket.artifacts_bucket.bucket
    path                = "secondary-artifacts-2/"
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

  # Primary Source
  source {
    type     = "GITHUB"
    location = "https://github.com/example/example-repo.git"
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

  tags = {
    Environment = "Development"
  }
}