provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "autograder_results" {
  bucket = "cs-autograder-results"
  acl    = "private"

  versioning {
    enabled = true
  }
}

resource "aws_iam_role" "codebuild_role" {
  name               = "CodeBuildAutograderRole"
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

resource "aws_iam_role_policy" "codebuild_policy" {
  name   = "CodeBuildAutograderPolicy"
  role   = aws_iam_role.codebuild_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = [
        "s3:PutObject",
        "s3:GetObject",
        "s3:DeleteObject",
      ]
      Resource  = "${aws_s3_bucket.autograder_results.arn}/*"
    }]
  })
}

resource "aws_codebuild_project" "autograder" {
  name          = "CSAutograder"
  description   = "Project to run student code for autograding"
  service_role  = aws_iam_role.codebuild_role.arn
  source {
    type            = "GITHUB"
    location        = "https://github.com/username/repo.git"
    git_clone_depth = 1
  }

  environment {
    compute_type                = "BUILD_GENERAL1_SMALL"
    image                       = "aws/codebuild/standard:5.0"
    type                        = "LINUX_CONTAINER"
    environment_variable {
      name  = "S3_BUCKET"
      value = aws_s3_bucket.autograder_results.bucket
    }
  }

  artifacts {
    type = "S3"
    location = aws_s3_bucket.autograder_results.bucket
    path     = "build_output/"
  }

  timeout_in_minutes = 60
}