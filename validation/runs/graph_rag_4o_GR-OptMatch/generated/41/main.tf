provider "aws" {
  region = "us-east-1"
}

# IAM Role for CodeBuild
data "aws_iam_policy_document" "assume_role" {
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
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
}

data "aws_iam_policy_document" "codebuild_policy" {
  statement {
    effect = "Allow"

    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents",
    ]

    resources = ["*"]
  }

  statement {
    effect = "Allow"

    actions = [
      "s3:*",
    ]

    resources = ["*"]
  }

  statement {
    effect = "Allow"

    actions = [
      "ec2:CreateNetworkInterface",
      "ec2:DescribeNetworkInterfaces",
      "ec2:DeleteNetworkInterface",
    ]

    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "codebuild_policy" {
  role   = aws_iam_role.codebuild_role.name
  policy = data.aws_iam_policy_document.codebuild_policy.json
}

# AWS CodeBuild Project
resource "aws_codebuild_project" "example" {
  name          = "example-codebuild-project"
  description   = "CodeBuild project with secondary sources and artifacts"
  service_role  = aws_iam_role.codebuild_role.arn
  build_timeout = 30

  # Main source repository
  source {
    type     = "GITHUB"
    location = "https://github.com/example/main-repo.git"
  }

  # Secondary sources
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
    type = "NO_ARTIFACTS"
  }

  # Secondary artifacts
  secondary_artifacts {
    artifact_identifier = "secondary-artifact-1"
    type                = "S3"
    location            = "example-bucket/artifacts/secondary-artifact-1"
  }

  secondary_artifacts {
    artifact_identifier = "secondary-artifact-2"
    type                = "S3"
    location            = "example-bucket/artifacts/secondary-artifact-2"
  }

  # Environment configuration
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

  tags = {
    Environment = "Development"
  }
}