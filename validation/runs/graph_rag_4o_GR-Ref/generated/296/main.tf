provider "aws" {
  region = "us-east-1"
}

# S3 Bucket to store autograder results
resource "aws_s3_bucket" "autograder_results" {
  bucket = "cs-class-autograder-results"
  acl    = "private"

  tags = {
    Name        = "CSClassAutograderResults"
    Environment = "Production"
  }
}

# S3 Bucket Policy to allow CodeBuild to write to the bucket
resource "aws_s3_bucket_policy" "autograder_results_policy" {
  bucket = aws_s3_bucket.autograder_results.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "codebuild.amazonaws.com"
        }
        Action = [
          "s3:PutObject",
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = [
          "${aws_s3_bucket.autograder_results.arn}",
          "${aws_s3_bucket.autograder_results.arn}/*"
        ]
      }
    ]
  })
}

# IAM Policy Document for CodeBuild Role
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
  name               = "codebuild-autograder-role"
  assume_role_policy = data.aws_iam_policy_document.codebuild_assume_role.json

  tags = {
    Name = "CodeBuildAutograderRole"
  }
}

# IAM Policy for CodeBuild Role
data "aws_iam_policy_document" "codebuild_policy" {
  statement {
    effect = "Allow"

    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]

    resources = ["*"]
  }

  statement {
    effect = "Allow"

    actions = [
      "s3:PutObject",
      "s3:GetObject",
      "s3:ListBucket"
    ]

    resources = [
      aws_s3_bucket.autograder_results.arn,
      "${aws_s3_bucket.autograder_results.arn}/*"
    ]
  }
}

# Attach IAM Policy to CodeBuild Role
resource "aws_iam_role_policy" "codebuild_policy" {
  role   = aws_iam_role.codebuild_role.id
  policy = data.aws_iam_policy_document.codebuild_policy.json
}

# CodeBuild Project for Autograder
resource "aws_codebuild_project" "autograder" {
  name          = "cs-class-autograder"
  description   = "CodeBuild project to run students' code and store results in S3"
  service_role  = aws_iam_role.codebuild_role.arn
  build_timeout = 10

  artifacts {
    type     = "S3"
    location = aws_s3_bucket.autograder_results.bucket
    name     = "autograder-results"
    packaging = "ZIP"
  }

  environment {
    compute_type                = "BUILD_GENERAL1_SMALL"
    image                       = "aws/codebuild/amazonlinux2-x86_64-standard:4.0"
    type                        = "LINUX_CONTAINER"
    image_pull_credentials_type = "CODEBUILD"

    environment_variable {
      name  = "GITHUB_TOKEN"
      value = "your-github-token" # Replace with a secure method to inject this value
      type  = "PLAINTEXT"
    }
  }

  source {
    type     = "GITHUB"
    location = "https://github.com/your-org/your-repo.git" # Replace with your GitHub repo URL

    git_submodules_config {
      fetch_submodules = true
    }
  }

  tags = {
    Name        = "CSClassAutograder"
    Environment = "Production"
  }
}