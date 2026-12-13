provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket to store CodeBuild output
resource "aws_s3_bucket" "codebuild_output" {
  bucket = "students-codebuild-output-bucket"
  acl    = "private"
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
  name               = "codebuild-service-role"
  assume_role_policy = data.aws_iam_policy_document.codebuild_assume_role.json
}

data "aws_iam_policy_document" "codebuild_policy" {
  statement {
    effect = "Allow"

    actions = [
      "s3:PutObject",
      "s3:GetObject",
      "s3:GetObjectVersion",
      "s3:ListBucket",
    ]

    resources = [
      aws_s3_bucket.codebuild_output.arn,
      "${aws_s3_bucket.codebuild_output.arn}/*",
    ]
  }

  statement {
    effect = "Allow"

    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents",
    ]

    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "codebuild_policy" {
  role   = aws_iam_role.codebuild_role.id
  policy = data.aws_iam_policy_document.codebuild_policy.json
}

# AWS CodeBuild Project
resource "aws_codebuild_project" "students_codebuild_project" {
  name          = "students-codebuild-project"
  description   = "CodeBuild project to build students' code and store output in S3"
  service_role  = aws_iam_role.codebuild_role.arn

  # Artifacts block to store output in S3
  artifacts {
    type     = "S3"
    location = aws_s3_bucket.codebuild_output.bucket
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
    Project     = "CodeBuild"
  }
}