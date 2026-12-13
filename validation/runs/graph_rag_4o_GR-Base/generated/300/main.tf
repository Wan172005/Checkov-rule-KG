provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket to store autograder results
resource "aws_s3_bucket" "autograder_results" {
  bucket = "cs-class-autograder-results"
  acl    = "private"
}

resource "aws_s3_bucket_acl" "autograder_results_acl" {
  bucket = aws_s3_bucket.autograder_results.id
  acl    = "private"
}

# Create a VPC
resource "aws_vpc" "autograder_vpc" {
  cidr_block = "10.0.0.0/16"
}

# Create private subnets within the VPC
resource "aws_subnet" "private_subnet_1" {
  vpc_id                  = aws_vpc.autograder_vpc.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = false
}

resource "aws_subnet" "private_subnet_2" {
  vpc_id                  = aws_vpc.autograder_vpc.id
  cidr_block              = "10.0.2.0/24"
  map_public_ip_on_launch = false
}

# Create a security group to restrict internet access
resource "aws_security_group" "autograder_sg" {
  name        = "autograder-security-group"
  vpc_id      = aws_vpc.autograder_vpc.id

  # Allow all inbound traffic within the VPC
  ingress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = [aws_vpc.autograder_vpc.cidr_block]
  }

  # Deny all outbound traffic (no internet access)
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = []
  }
}

# IAM role for CodeBuild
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
  name               = "codebuild-autograder-role"
  assume_role_policy = data.aws_iam_policy_document.codebuild_assume_role.json
}

data "aws_iam_policy_document" "codebuild_policy" {
  statement {
    effect = "Allow"

    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents",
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

resource "aws_iam_role_policy" "codebuild_policy" {
  role   = aws_iam_role.codebuild_role.name
  policy = data.aws_iam_policy_document.codebuild_policy.json
}

# CodeBuild project for the autograder
resource "aws_codebuild_project" "autograder_project" {
  name          = "cs-class-autograder"
  description   = "Autograder for CS class"
  service_role  = aws_iam_role.codebuild_role.arn
  build_timeout = 10

  artifacts {
    type = "S3"
    location = aws_s3_bucket.autograder_results.bucket
  }

  environment {
    compute_type                = "BUILD_GENERAL1_SMALL"
    image                       = "aws/codebuild/amazonlinux2-x86_64-standard:4.0"
    type                        = "LINUX_CONTAINER"
    image_pull_credentials_type = "CODEBUILD"

    environment_variable {
      name  = "GITHUB_REPO"
      value = "https://github.com/example/cs-class-student-code.git"
    }
  }

  source {
    type     = "GITHUB"
    location = "https://github.com/example/cs-class-student-code.git"
    git_clone_depth = 1
  }

  vpc_config {
    vpc_id = aws_vpc.autograder_vpc.id

    subnets = [
      aws_subnet.private_subnet_1.id,
      aws_subnet.private_subnet_2.id,
    ]

    security_group_ids = [
      aws_security_group.autograder_sg.id,
    ]
  }

  tags = {
    Environment = "Autograder"
  }
}