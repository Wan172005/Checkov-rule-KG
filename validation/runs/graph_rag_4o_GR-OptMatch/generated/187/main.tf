provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Fetch the latest Amazon Linux 2 AMI
data "aws_ami" "amazon_linux_2" {
  most_recent = true

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"] # Amazon Linux 2 AMI naming convention
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["137112412989"] # Amazon's official account ID for Amazon Linux 2
}

# Create an EC2 instance using the latest Amazon Linux 2 AMI
resource "aws_instance" "example" {
  ami           = data.aws_ami.amazon_linux_2.id
  instance_type = "t2.micro" # Free tier eligible instance type

  tags = {
    Name = "AmazonLinux2Instance"
  }
}