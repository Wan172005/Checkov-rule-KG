provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "autograder_vpc" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "autograder_subnet" {
  vpc_id            = aws_vpc.autograder_vpc.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"
}

resource "aws_security_group" "autograder_sg" {
  vpc_id = aws_vpc.autograder_vpc.id

  ingress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = []
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = [aws_vpc.autograder_vpc.cidr_block]
  }
}

resource "aws_iam_role" "codebuild_role" {
  name               = "autograder_codebuild_role"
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
      }
    ]
  })
}

resource "aws_iam_policy" "codebuild_policy" {
  name        = "autograder_codebuild_policy"
  description = "Policy for CodeBuild to access S3 and logs"
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = ["s3:GetObject", "s3:PutObject", "s3:ListBucket"]
        Resource = ["${aws_s3_bucket.autograder_bucket.arn}", "${aws_s3_bucket.autograder_bucket.arn}/*"]
        Effect   = "Allow"
      },
      {
        Action   = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"]
        Resource = "*"
        Effect   = "Allow"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "codebuild_attachment" {
  role       = aws_iam_role.codebuild_role.name
  policy_arn = aws_iam_policy.codebuild_policy.arn
}

resource "aws_s3_bucket" "autograder_bucket" {
  bucket = "autograder-bucket-${random_string.bucket_suffix.result}"

  versioning {
    enabled = true
  }
}

resource "random_string" "bucket_suffix" {
  length  = 6
  special = false
}

resource "aws_codebuild_project" "autograder_project" {
  name          = "autograder-project"
  description   = "Project to run autograder for CS class"
  service_role  = aws_iam_role.codebuild_role.arn
  environment {
    compute_type              = "BUILD_GENERAL1_SMALL"
    image                     = "aws/codebuild/standard:5.0"
    type                      = "LINUX_CONTAINER"
    privileged_mode           = false
    environment_variable {
      name  = "GITHUB_REPO"
      value = "https://github.com/students/repo-name.git"
    }
  }
  source {
    type      = "GITHUB"
    location  = "https://github.com/students/repo-name.git"
    buildspec = <<EOF
version: 0.2
phases:
  install:
    runtime-versions:
      python: 3.8
  build:
    commands:
      - echo "Running tests..."
      - python -m unittest discover > result.log
      - aws s3 cp result.log s3://${aws_s3_bucket.autograder_bucket.bucket} 
EOF
  }
  vpc_config {
    vpc_id             = aws_vpc.autograder_vpc.id
    subnets            = [aws_subnet.autograder_subnet.id]
    security_group_ids = [aws_security_group.autograder_sg.id]
  }
}