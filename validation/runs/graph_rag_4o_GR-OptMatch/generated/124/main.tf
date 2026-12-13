provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

data "aws_ami" "amazon_linux_2" {
  most_recent = true

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"] # Amazon Linux 2 AMI naming convention
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"] # Hardware Virtual Machine
  }

  owners = ["137112412989"] # Amazon's AWS account ID
}

output "latest_amazon_linux_2_ami" {
  value = data.aws_ami.amazon_linux_2.id
}