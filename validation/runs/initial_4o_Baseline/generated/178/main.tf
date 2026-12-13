provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "sagemaker_role" {
  name = "sagemaker_execution_role"

  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "sagemaker.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF
}

resource "aws_iam_role_policy" "sagemaker_policy" {
  name   = "sagemaker_policy"
  role   = aws_iam_role.sagemaker_role.id

  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "logs:CreateLogGroup",
        "logs:CreateLogStream",
        "logs:PutLogEvents"
      ],
      "Resource": "*"
    },
    {
      "Effect": "Allow",
      "Action": "s3:*",
      "Resource": "*"
    }
  ]
}
EOF
}

resource "aws_sagemaker_model" "kmeans_model" {
  name       = "kmeans-model"
  execution_role_arn = aws_iam_role.sagemaker_role.arn

  primary_container {
    image = "811284229777.dkr.ecr.us-west-2.amazonaws.com/sagemaker-kmeans:latest"

    model_data_url = "s3://your-bucket-name/path/to/model.tar.gz"
  }
}