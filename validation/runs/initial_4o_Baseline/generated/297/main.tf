provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "code_build_output" {
  bucket = "student-code-build-output"
  acl    = "private"
}

resource "aws_iam_role" "codebuild_role" {
  name = "codebuild-s3-access-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Principal = {
        Service = "codebuild.amazonaws.com"
      }
      Effect    = "Allow"
      Sid       = "
    }]
  })
}

resource "aws_iam_policy" "codebuild_s3_policy" {
  name        = "codebuild-s3-policy"
  description = "Policy for CodeBuild to access S3 bucket"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = [
        "s3:PutObject",
        "s3:GetObject",
        "s3:ListBucket"
      ]
      Effect   = "Allow"
      Resource = [
        aws_s3_bucket.code_build_output.arn,
        "${aws_s3_bucket.code_build_output.arn}/*"
      ]
    }]
  })
}

resource "aws_iam_role_policy_attachment" "codebuild_attachment" {
  policy_arn = aws_iam_policy.codebuild_s3_policy.arn
  role       = aws_iam_role.codebuild_role.name
}

resource "aws_codebuild_project" "student_code_build" {
  name          = "student-code-build-project"
  description   = "CodeBuild project for student code outputs"
  service_role  = aws_iam_role.codebuild_role.arn
  build_timeout = 5

  artifacts {
    type     = "S3"
    location = aws_s3_bucket.code_build_output.bucket
    name     = "output.zip"
    packaging = "ZIP"
  }

  environment {
    compute_type                = "BUILD_GENERAL1_SMALL"
    image                       = "alpine"
    type                        = "LINUX_CONTAINER"
  }

  source {
    type            = "GITHUB"
    location        = "github.com/source-location"
    git_clone_depth = 1
  }
}