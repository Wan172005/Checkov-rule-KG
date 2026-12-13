provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "codebuild_role" {
  name               = "codebuild-autograder-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Principal = {
          Service = "codebuild.amazonaws.com"
        }
        Effect    = "Allow"
        Sid       = "
      },
    ]
  })
}

resource "aws_iam_policy" "codebuild_policy" {
  name        = "codebuild-autograder-policy"
  description = "Policy for CodeBuild to access GitHub and store results"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "codebuild:BatchGetBuilds",
          "codebuild:StartBuild"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "attach_policy" {
  policy_arn = aws_iam_policy.codebuild_policy.arn
  role       = aws_iam_role.codebuild_role.name
}

resource "aws_s3_bucket" "autograder_results" {
  bucket = "autograder-results-bucket-123456"
  acl    = "private"
}

resource "aws_codebuild_project" "autograder_project" {
  name           = "autograder-project"
  description    = "CodeBuild project for running student submissions"
  service_role   = aws_iam_role.codebuild_role.arn
  environment {
    compute_type = "BUILD_GENERAL1_SMALL"
    image        = "aws/codebuild/standard:5.0"
    type         = "LINUX_CONTAINER"

    environment_variable {
      name  = "RESULT_BUCKET"
      value = aws_s3_bucket.autograder_results.bucket
    }
  }

  source {
    type      = "GITHUB"
    location  = "https://github.com/username/repo.git"
    buildspec = file("buildspec.yml")
  }

  artifacts {
    type = "S3"
    location = aws_s3_bucket.autograder_results.bucket
    packaging = "ZIP"
  }

  timeout_in_minutes = 30
}