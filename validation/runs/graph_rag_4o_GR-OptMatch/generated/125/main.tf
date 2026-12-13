# Configure the AWS provider
provider "aws" {
  region = "us-east-1" # Specify the desired AWS region
}

# Data source to fetch the latest Amazon Linux 2 AMI
data "aws_ami" "amazon_linux_2" {
  most_recent = true

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"] # Amazon Linux 2 naming convention
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["137112412989"] # Amazon's AWS account ID
}

# Output the AMI ID for reference
output "amazon_linux_2_ami_id" {
  value = data.aws_ami.amazon_linux_2.id
}