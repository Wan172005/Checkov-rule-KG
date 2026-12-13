provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "sagemaker_role" {
  name = "SageMakerExecutionRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Principal = {
          Service = "sagemaker.amazonaws.com"
        }
        Effect    = "Allow"
        Sid       = "
      },
    ]
  })
}

resource "aws_iam_policy" "sagemaker_policy" {
  name = "SageMakerPolicy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = [
          "s3:*",
          "ecr:*",
          "logs:*",
          "sagemaker:*"
        ]
        Effect   = "Allow"
        Resource = "*"
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "sagemaker_attachment" {
  role       = aws_iam_role.sagemaker_role.name
  policy_arn = aws_iam_policy.sagemaker_policy.arn
}

resource "aws_sagemaker_pipeline" "example_pipeline" {
  name              = "ExamplePipeline"
  role_arn          = aws_iam_role.sagemaker_role.arn
  pipeline_display_name = "Example SageMaker Pipeline"
  
  pipeline_definition = jsonencode({
    PipelineDefinition = {
      # Example definition, this should be modified based on specific pipeline steps
      PipelineExperimentConfig = {
        ExperimentName  = "ExampleExperiment"
        TrialName       = "ExampleTrial"
      },
      PipelineSteps = [
        {
          StepType    = "Processing"
          StepName    = "ExampleProcessingStep"
          Arguments = {
            ProcessingInputConfig  = [{
              InputName = "input_data"
              S3Input = {
                S3Uri = "s3://your-bucket/input/"
                LocalPath = "/opt/ml/processing/input/"
                S3DataType = "S3Prefix"
                S3ContentType = "application/x-s3"
                S3DataDistributionType = "FullyReplicated"
              }
            }]
            ProcessingOutputConfig = [{
              OutputName = "output_data"
              S3Output = {
                S3Uri = "s3://your-bucket/output/"
                LocalPath = "/opt/ml/processing/output/"
                S3UploadMode = "Continuous"
              }
            }]
          }
        }
      ]
    }
  })
}