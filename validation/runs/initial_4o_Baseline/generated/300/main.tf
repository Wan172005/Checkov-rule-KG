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
  name   = "autograder_sg"
  vpc_id = aws_vpc.autograder_vpc.id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["10.0.0.0/16"] // Allow internal traffic
  }

  ingress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = []
  }
}

resource "aws_s3_bucket" "student_code_bucket" {
  bucket = "cs-autograder-student-code-bucket"
  acl    = "private"
}

resource "aws_codebuild_project" "autograder_project" {
  name          = "cs-autograder-project"
  description   = "CodeBuild project to autograde student submissions"
  build_timeout = 30

  environment {
    compute_type                = "BUILD_GENERAL1_SMALL"
    image                       = "aws/codebuild/standard:5.0"
    type                        = "LINUX_CONTAINER"
    privileged_mode             = true
    environment_variable {
      name  = "BUCKET_NAME"
      value = aws_s3_bucket.student_code_bucket.bucket
    }
  }

  service_role = aws_iam_role.codebuild_service_role.arn
  source {
    type            = "GITHUB"
    location        = "https://github.com/<username>/<repository>.git"
    buildspec       = "buildspec.yml"
    report_build_status = true
  }

  vpc_config {
    vpc_id             = aws_vpc.autograder_vpc.id
    subnet_ids        = [aws_subnet.autograder_subnet.id]
    security_group_ids = [aws_security_group.autograder_sg.id]
  }
}

resource "aws_iam_role" "codebuild_service_role" {
  name               = "codebuild-autograder-service-role"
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
  name   = "codebuild-autograder-policy"
  role   = aws_iam_role.codebuild_service_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.student_code_bucket.arn,
          "${aws_s3_bucket.student_code_bucket.arn}/*"
        ]
      }
    ]
  })
}