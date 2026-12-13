provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "codebuild_role" {
  name               = "codebuild_role"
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
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "codebuild_policy" {
  role       = aws_iam_role.codebuild_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSCodeBuildAdminAccess"
}

resource "aws_codebuild_project" "example" {
  name          = "example-codebuild-project"
  description   = "An example CodeBuild project"
  role          = aws_iam_role.codebuild_role.arn
  service_role  = aws_iam_role.codebuild_role.arn

  source {
    type            = "CODEPIPELINE"
    location        = "example-source-location"
    buildspec       = "buildspec.yml"
  }

  secondary_sources {
    source_identifier = "secondary-source"
    source {
      type     = "GITHUB"
      location = "https://github.com/example/secondary-repo.git"
      buildspec = "secondary-buildspec.yml"
    }
  }

  artifacts {
    type = "CODEPIPELINE"
    location = "example-artifact-location"
  }

  secondary_artifacts {
    artifact_identifier = "secondary-artifact"
    artifacts {
      type = "S3"
      location = "s3://example-bucket/secondary-artifacts/"
    }
  }

  environment {
    compute_type                = "BUILD_GENERAL1_SMALL"
    image                       = "aws/codebuild/standard:5.0"
    type                        = "LINUX_CONTAINER"
    environment_variable {
      name  = "ENV_VAR_1"
      value = "example_value_1"
    }
    environment_variable {
      name  = "ENV_VAR_2"
      value = "example_value_2"
    }
  }

  timeout_in_minutes = 60
  queued_timeout_in_minutes = 480
}