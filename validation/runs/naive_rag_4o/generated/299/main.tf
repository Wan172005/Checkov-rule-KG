provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket for storing autograder results
resource "aws_s3_bucket" "autograder_results" {
  bucket = "cs-class-autograder-results"
  acl    = "private"

  versioning {
    enabled = true
  }

  server_side_encryption_configuration {
    rule {
      apply_server_side_encryption_by_default {
        sse_algorithm = "AES256"
      }
    }
  }
}

# Create a VPC
resource "aws_vpc" "autograder_vpc" {
  cidr_block = "10.0.0.0/16"
}

# Create private subnets
resource "aws_subnet" "private_subnet" {
  count             = 2
  vpc_id            = aws_vpc.autograder_vpc.id
  cidr_block        = "10.0.${count.index}.0/24"
  map_public_ip_on_launch = false
}

# Create a security group to restrict internet access
resource "aws_security_group" "no_internet_access" {
  vpc_id = aws_vpc.autograder_vpc.id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = []
  }

  ingress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["10.0.0.0/16"] # Allow internal communication within the VPC
  }
}

# IAM role for CodeBuild
resource "aws_iam_role" "codebuild_role" {
  name = "codebuild-autograder-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action    = "sts:AssumeRole",
        Effect    = "Allow",
        Principal = {
          Service = "codebuild.amazonaws.com"
        }
      }
    ]
  })
}

# IAM policy for CodeBuild to access S3 bucket
resource "aws_iam_policy" "codebuild_s3_policy" {
  name        = "codebuild-s3-access-policy"
  description = "Policy for CodeBuild to access S3 bucket"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action   = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:ListBucket"
        ],
        Effect   = "Allow",
        Resource = [
          aws_s3_bucket.autograder_results.arn,
          "${aws_s3_bucket.autograder_results.arn}/*"
        ]
      }
    ]
  })
}

# Attach the policy to the IAM role
resource "aws_iam_role_policy_attachment" "codebuild_s3_attachment" {
  role       = aws_iam_role.codebuild_role.name
  policy_arn = aws_iam_policy.codebuild_s3_policy.arn
}

# CodeBuild project
resource "aws_codebuild_project" "autograder_project" {
  name          = "cs-class-autograder"
  description   = "CodeBuild project for CS class autograder"
  service_role  = aws_iam_role.codebuild_role.arn

  source {
    type      = "GITHUB"
    location  = "https://github.com/your-org/your-repo.git"
    git_clone_depth = 1
    report_build_status = true
  }

  environment {
    compute_type                = "BUILD_GENERAL1_SMALL"
    image                       = "aws/codebuild/standard:5.0"
    type                        = "LINUX_CONTAINER"
    privileged_mode             = false
    environment_variables = [
      {
        name  = "S3_BUCKET_NAME"
        value = aws_s3_bucket.autograder_results.bucket
      }
    ]
  }

  vpc_config {
    vpc_id            = aws_vpc.autograder_vpc.id
    subnets           = aws_subnet.private_subnet[*].id
    security_group_ids = [aws_security_group.no_internet_access.id]
  }

  artifacts {
    type = "NO_ARTIFACTS"
  }

  cache {
    type = "NO_CACHE"
  }

  build_timeout = 60
}