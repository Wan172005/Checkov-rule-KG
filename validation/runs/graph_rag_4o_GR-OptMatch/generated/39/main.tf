provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket for secondary artifacts
resource "aws_s3_bucket" "secondary_artifacts_bucket" {
  bucket = "codebuild-secondary-artifacts-bucket-example"
  acl    = "private"
}

# Create an IAM role for CodeBuild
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
    ]

    resources = ["*"]
  }

  statement {
    effect = "Allow"

    actions = [
      "s3:PutObject",
      "s3:GetObject",
      "s3:GetBucketLocation",
      "s3:ListBucket",
    ]

    resources = [
      aws_s3_bucket.secondary_artifacts_bucket.arn,
      "${aws_s3_bucket.secondary_artifacts_bucket.arn}/*",
    ]
  }
}

resource "aws_iam_role_policy" "codebuild_policy" {
  role   = aws_iam_role.codebuild_role.id
  policy = data.aws_iam_policy_document.codebuild_policy.json
}

# Create the CodeBuild project
resource "aws_codebuild_project" "example" {
  name          = "example-codebuild-project"
  description   = "An example CodeBuild project with secondary artifacts"
  service_role  = aws_iam_role.codebuild_role.arn
  build_timeout = 5

  # Primary artifact (no artifacts for simplicity)
  artifacts {
    type = "NO_ARTIFACTS"
  }

  # Secondary artifacts
  secondary_artifacts {
    artifact_identifier = "secondary-artifact-1"
    type                = "S3"
    location            = aws_s3_bucket.secondary_artifacts_bucket.bucket
    name                = "build-output"
    namespace_type      = "BUILD_ID"
    packaging           = "ZIP"
    path                = "artifacts"
  }

  # Build environment
  environment {
    compute_type                = "BUILD_GENERAL1_SMALL"
    image                       = "aws/codebuild/amazonlinux2-x86_64-standard:4.0"
    type                        = "LINUX_CONTAINER"
    image_pull_credentials_type = "CODEBUILD"

    environment_variable {
      name  = "EXAMPLE_ENV_VAR"
      value = "example-value"
    }
  }

  # Source configuration
  source {
    type     = "GITHUB"
    location = "https://github.com/example/example-repo.git"
  }

  tags = {
    Environment = "Example"
  }
}