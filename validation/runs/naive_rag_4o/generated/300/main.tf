provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket to store autograder results
resource "aws_s3_bucket" "autograder_results" {
  bucket = "cs-class-autograder-results"
  acl    = "private"

  versioning {
    enabled = true
  }

  tags = {
    Name        = "CSClassAutograderResults"
    Environment = "Production"
  }
}

# Create a VPC
resource "aws_vpc" "autograder_vpc" {
  cidr_block = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "AutograderVPC"
  }
}

# Create a private subnet within the VPC
resource "aws_subnet" "autograder_subnet" {
  vpc_id                  = aws_vpc.autograder_vpc.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = false

  tags = {
    Name = "AutograderSubnet"
  }
}

# Create a security group to restrict internet access
resource "aws_security_group" "autograder_sg" {
  name        = "AutograderSecurityGroup"
  description = "Security group for the autograder to prevent internet access"
  vpc_id      = aws_vpc.autograder_vpc.id

  # Allow all outbound traffic within the VPC
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = [aws_vpc.autograder_vpc.cidr_block]
  }

  # No inbound rules (CodeBuild will not accept incoming connections)
  ingress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = []
  }

  tags = {
    Name = "AutograderSG"
  }
}

# Create an IAM role for CodeBuild
resource "aws_iam_role" "codebuild_role" {
  name = "CodeBuildAutograderRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "codebuild.amazonaws.com"
        }
      }
    ]
  })
}

# Attach a policy to the IAM role to allow access to the S3 bucket
resource "aws_iam_policy" "codebuild_policy" {
  name        = "CodeBuildAutograderPolicy"
  description = "Policy for CodeBuild to access S3 bucket"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:ListBucket"
        ]
        Effect   = "Allow"
        Resource = [
          aws_s3_bucket.autograder_results.arn,
          "${aws_s3_bucket.autograder_results.arn}/*"
        ]
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "codebuild_policy_attachment" {
  role       = aws_iam_role.codebuild_role.name
  policy_arn = aws_iam_policy.codebuild_policy.arn
}

# Create a CodeBuild project
resource "aws_codebuild_project" "autograder_project" {
  name          = "CSClassAutograder"
  description   = "CodeBuild project for CS class autograder"
  service_role  = aws_iam_role.codebuild_role.arn
  build_timeout = 60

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
        name  = "RESULTS_BUCKET"
        value = aws_s3_bucket.autograder_results.bucket
      }
    ]
  }

  vpc_config {
    vpc_id              = aws_vpc.autograder_vpc.id
    subnets             = [aws_subnet.autograder_subnet.id]
    security_group_ids  = [aws_security_group.autograder_sg.id]
  }

  tags = {
    Name = "CSClassAutograder"
  }
}