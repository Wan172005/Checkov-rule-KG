provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "example" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "example" {
  vpc_id     = aws_vpc.example.id
  cidr_block = "10.0.0.0/24"
}

resource "aws_security_group" "example" {
  vpc_id = aws_vpc.example.id

  // No ingress and egress rules to block internet access
}

resource "aws_s3_bucket" "code_build_output" {
  bucket = "code-build-output-bucket-${random_string.bucket_suffix.result}"
}

resource "random_string" "bucket_suffix" {
  length  = 8
  special = false
}

resource "aws_codebuild_project" "example" {
  name          = "example-codebuild-project"
  description   = "A CodeBuild project to build student code."
  build_timeout = 5

  artifacts {
    type     = "S3"
    location = aws_s3_bucket.code_build_output.bucket
  }

  environment {
    compute_type = "BUILD_GENERAL1_SMALL"
    image        = "alpine"
    type         = "LINUX_CONTAINER"
  }

  source {
    type            = "GITHUB"
    location        = "github.com/source-location"
    git_clone_depth = 1
  }

  vpc_config {
    vpc_id = aws_vpc.example.id
    subnets = [aws_subnet.example.id]
    security_group_ids = [aws_security_group.example.id]
  }
}