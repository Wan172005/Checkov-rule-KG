provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "autograder_bucket" {
  bucket = "cs-class-autograder-results"
  acl    = "private"
}

resource "aws_iam_role" "codebuild_role" {
  name = "codebuild_autograder_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Principal = {
          Service = "codebuild.amazonaws.com"
        }
        Effect = "Allow"
        Sid    = "
      },
    ]
  })
}

resource "aws_iam_policy" "codebuild_policy" {
  name = "codebuild_autograder_policy"
  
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
        Resource = [
          aws_s3_bucket.autograder_bucket.arn,
          "${aws_s3_bucket.autograder_bucket.arn}/*"
        ]
      },
      {
        Effect = "Allow"
        Action = "logs:*"
        Resource = "*"
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "codebuild_role_policy_attachment" {
  policy_arn = aws_iam_policy.codebuild_policy.arn
  role       = aws_iam_role.codebuild_role.name
}

resource "aws_codebuild_project" "autograder_project" {
  name          = "cs-class-autograder"
  description   = "A CodeBuild project for grading student submissions from GitHub"
  build_timeout = 5

  environment {
    compute_type = "BUILD_GENERAL1_SMALL"
    image        = "aws/codebuild/standard:5.0"
    type         = "LINUX_CONTAINER"
    environment_variable {
      name  = "S3_BUCKET"
      value = aws_s3_bucket.autograder_bucket.bucket
    }
  }

  service_role = aws_iam_role.codebuild_role.arn

  source {
    type      = "GITHUB"
    location  = "https://github.com/student-repo/sample-code"
    buildspec = "buildspec.yml"
  }
  
  artifacts {
    type = "S3"
    location = aws_s3_bucket.autograder_bucket.bucket
    packaging = "ZIP"
  }
}

output "s3_bucket_name" {
  value = aws_s3_bucket.autograder_bucket.bucket
}

output "codebuild_project_name" {
  value = aws_codebuild_project.autograder_project.name
}