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
  name               = "codebuild-role"
  assume_role_policy = data.aws_iam_policy_document.codebuild_assume_role_policy.json
}

data "aws_iam_policy_document" "codebuild_permissions_policy" {
  statement {
    effect = "Allow"

    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents",
      "s3:GetObject",
      "s3:PutObject",
      "s3:ListBucket",
    ]

    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "codebuild_permissions" {
  role   = aws_iam_role.codebuild_role.name
  policy = data.aws_iam_policy_document.codebuild_permissions_policy.json
}

# AWS CodeBuild Project
resource "aws_codebuild_project" "example" {
  name          = "example-codebuild-project"
  description   = "CodeBuild project with secondary sources and artifacts"
  service_role  = aws_iam_role.codebuild_role.arn
  build_timeout = 30

  # Main Artifacts
  artifacts {
    type = "NO_ARTIFACTS"
  }

  # Secondary Artifacts
  secondary_artifacts {
    artifact_identifier = "secondary-artifact-1"
    type                = "S3"
    location            = "my-secondary-artifact-bucket"
    name                = "artifact-output-1"
    packaging           = "ZIP"
    path                = "builds/"
  }

  secondary_artifacts {
    artifact_identifier = "secondary-artifact-2"
    type                = "S3"
    location            = "my-secondary-artifact-bucket"
    name                = "artifact-output-2"
    packaging           = "ZIP"
    path                = "builds/"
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