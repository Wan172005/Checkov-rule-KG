provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "codebuild_role" {
  name               = "codebuild-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Action    = "sts:AssumeRole",
      Effect    = "Allow",
      Principal = {
        Service = "codebuild.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "codebuild_policy_attachment" {
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSCodeBuildAdminAccess"
  role       = aws_iam_role.codebuild_role.name
}

resource "aws_codebuild_project" "example" {
  name          = "example-codebuild-project"
  description   = "An example AWS CodeBuild project"
  service_role  = aws_iam_role.codebuild_role.arn
  artifacts {
    type = "S3"
    location = "my-bucket"
    packaging = "ZIP"
    path = "build-output"
  }

  environment {
    compute_type = "BUILD_GENERAL1_SMALL"
    image        = "aws/codebuild/standard:5.0"
    type         = "LINUX_CONTAINER"
    environment_variable {
      name  = "ENV_VAR_NAME"
      value = "value"
    }
  }

  source {
    type      = "GITHUB"
    location  = "https://github.com/username/repo.git"
    buildspec = "buildspec.yml"

    git_clone_depth = 1
    report_build_status = true
  }

  cache {
    paths = [
      "/root/.m2/**/*",
      "/root/.npm/**/*"
    ]
  }

  tags = {
    "Environment" = "development"
  }
}