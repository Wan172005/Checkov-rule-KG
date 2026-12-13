provider "aws" {
  region = "us-east-1"
}

# Create an IAM role for SageMaker Pipeline
data "aws_iam_policy_document" "sagemaker_pipeline_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["sagemaker.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "sagemaker_pipeline_role" {
  name               = "sagemaker_pipeline_role"
  assume_role_policy = data.aws_iam_policy_document.sagemaker_pipeline_assume_role_policy.json

  tags = {
    Name = "SageMakerPipelineRole"
  }
}

resource "aws_iam_role_policy" "sagemaker_pipeline_policy" {
  name   = "sagemaker_pipeline_policy"
  role   = aws_iam_role.sagemaker_pipeline_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:ListBucket"
        ],
        Effect   = "Allow",
        Resource = [
          aws_s3_bucket.pipeline_bucket.arn,
          "${aws_s3_bucket.pipeline_bucket.arn}/*"
        ]
      },
      {
        Action = [
          "sagemaker:*"
        ],
        Effect   = "Allow",
        Resource = "*"
      }
    ]
  })
}

# Create an S3 bucket to store the pipeline definition
resource "aws_s3_bucket" "pipeline_bucket" {
  bucket = "sagemaker-pipeline-definition-bucket"

  tags = {
    Name        = "SageMakerPipelineBucket"
    Environment = "Production"
  }
}

# Create an S3 object for the pipeline definition
resource "aws_s3_object" "pipeline_definition" {
  bucket = aws_s3_bucket.pipeline_bucket.id
  key    = "pipeline-definition.json"
  content = jsonencode({
    Version = "2020-12-01"
    Steps = [
      {
        Name = "ExampleStep",
        Type = "Fail",
        Arguments = {
          ErrorMessage = "This is a test step."
        }
      }
    ]
  })

  tags = {
    Name = "PipelineDefinition"
  }
}

# Create the SageMaker Pipeline
resource "aws_sagemaker_pipeline" "example_pipeline" {
  pipeline_name         = "example-pipeline"
  pipeline_display_name = "Example Pipeline"
  role_arn              = aws_iam_role.sagemaker_pipeline_role.arn

  pipeline_definition_s3_location {
    bucket     = aws_s3_bucket.pipeline_bucket.id
    object_key = aws_s3_object.pipeline_definition.key
  }

  tags = {
    Name        = "ExamplePipeline"
    Environment = "Production"
  }
}