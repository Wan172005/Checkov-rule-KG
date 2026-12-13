provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Retrieve the latest Amazon Linux 2 AMI
data "aws_ami" "amazon_linux_2" {
  most_recent = true

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "owner-alias"
    values = ["amazon"]
  }

  owners = ["137112412989"] # Amazon's official account ID
}

# Create an EC2 instance using the latest Amazon Linux 2 AMI
resource "aws_instance" "amazon_linux_2_instance" {
  ami           = data.aws_ami.amazon_linux_2.id
  instance_type = "t2.micro" # Free Tier eligible instance type

  tags = {
    Name = "AmazonLinux2Instance"
  }
}