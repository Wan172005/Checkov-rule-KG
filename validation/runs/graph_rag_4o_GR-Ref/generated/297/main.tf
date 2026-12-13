provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket to store CodeBuild output artifacts
resource "aws_s3_bucket" "codebuild_artifacts" {
  bucket = "students-codebuild-output"
  acl    = "private"
}

# IAM policy document for CodeBuild to assume the role
data "aws_iam_policy_document" "codebuild_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["codebuild.amazonaws.com"]
    }
  }
}

# IAM role for CodeBuild
resource "aws_iam_role" "codebuild_role" {
  name               = "codebuild_role"
  assume_role_policy = data.aws_iam_policy_document.codebuild_assume_role_policy.json
}

# IAM policy document for permissions
data "aws_iam_policy_document" "codebuild_permissions_policy" {
  statement {
    effect = "Allow"

    actions = [
      "s3:PutObject",
      "s3:GetObject",
      "s3:ListBucket"
    ]

    resources = [
      aws_s3_bucket.codebuild_artifacts.arn,
      "${aws_s3_bucket.codebuild_artifacts.arn}/*"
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

# Attach the permissions policy to the IAM role
resource "aws_iam_role_policy" "codebuild_permissions" {
  role   = aws_iam_role.codebuild_role.name
  policy = data.aws_iam_policy_document.codebuild_permissions_policy.json
}

# CodeBuild project
resource "aws_codebuild_project" "students_codebuild_project" {
  name          = "students-codebuild-project"
  description   = "CodeBuild project to build students' code and store output in S3"
  service_role  = aws_iam_role.codebuild_role.arn

  # Artifacts block to store output in S3
  artifacts {
    type     = "S3"
    location = aws_s3_bucket.codebuild_artifacts.bucket
  }

  # Environment block
  environment {
    compute_type = "BUILD_GENERAL1_SMALL"
    image        = "alpine"
    type         = "LINUX_CONTAINER"
  }

  # Source block
  source {
    type            = "GITHUB"
    location        = "https://github.com/source-location"
    git_clone_depth = 1
  }

  tags = {
    Environment = "Students"
  }
}