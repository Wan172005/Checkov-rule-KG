provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "sagemaker_pipeline_role" {
  name = "sagemaker_pipeline_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "sagemaker.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_policy" "sagemaker_pipeline_policy" {
  name        = "sagemaker_pipeline_policy"
  description = "Policy for SageMaker pipeline to access necessary resources"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:ListBucket",
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "sagemaker_pipeline_policy_attachment" {
  role       = aws_iam_role.sagemaker_pipeline_role.name
  policy_arn = aws_iam_policy.sagemaker_pipeline_policy.arn
}

resource "aws_sagemaker_pipeline" "example" {
  pipeline_name         = "example-pipeline"
  pipeline_display_name = "Example SageMaker Pipeline"
  role_arn              = aws_iam_role.sagemaker_pipeline_role.arn

  pipeline_definition = jsonencode({
    Version = "2020-12-01"
    Steps = [
      {
        Name = "Step1"
        Type = "Processing"
        Arguments = {
          InputDataConfig = [
            {
              ChannelName = "input"
              DataSource = {
                S3DataSource = {
                  S3Uri = "s3://example-bucket/input-data/"
                  S3DataType = "S3Prefix"
                }
              }
            }
          ]
          OutputDataConfig = {
            S3OutputPath = "s3://example-bucket/output-data/"
          }
          ProcessingResources = {
            ClusterConfig = {
              InstanceCount = 1
              InstanceType  = "ml.m5.large"
              VolumeSizeInGB = 30
            }
          }
        }
      }
    ]
  })

  tags = {
    Environment = "Development"
    Project     = "SageMakerPipeline"
  }
}