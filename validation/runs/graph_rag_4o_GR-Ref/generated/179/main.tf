provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create an IAM role for SageMaker
resource "aws_iam_role" "sagemaker_role" {
  name               = "sagemaker-notebook-role"
  assume_role_policy = data.aws_iam_policy_document.sagemaker_assume_role_policy.json
}

# Define the trust policy for the IAM role
data "aws_iam_policy_document" "sagemaker_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["sagemaker.amazonaws.com"]
    }
  }
}

# Attach the AmazonSageMakerFullAccess managed policy to the IAM role
resource "aws_iam_role_policy_attachment" "sagemaker_policy_attachment" {
  role       = aws_iam_role.sagemaker_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSageMakerFullAccess"
}

# Create a subnet in the default VPC
resource "aws_subnet" "default" {
  vpc_id     = data.aws_vpc.default.id
  cidr_block = "10.0.1.0/24"

  tags = {
    Name = "SageMakerSubnet"
  }
}

# Fetch the default VPC
data "aws_vpc" "default" {
  default = true
}

# Create the SageMaker Notebook Instance
resource "aws_sagemaker_notebook_instance" "notebook" {
  name          = "sagemaker-notebook-instance"
  instance_type = "ml.t2.medium"
  role_arn      = aws_iam_role.sagemaker_role.arn
  subnet_id     = aws_subnet.default.id
  volume_size   = 10 # Optional: Increase volume size to 10 GB
  root_access   = "Enabled" # Optional: Allow root access

  tags = {
    Name = "SageMakerNotebook"
  }
}