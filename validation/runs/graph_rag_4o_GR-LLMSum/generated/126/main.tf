provider "aws" {
  region = "us-east-1"
}

# Fetch the latest Amazon Linux 2 AMI
data "aws_ami" "amazon_linux_2" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

# Create an EC2 instance with the specified CPU configuration
resource "aws_instance" "example" {
  ami           = data.aws_ami.amazon_linux_2.id
  instance_type = "t3.medium" # Choose an instance type that supports CPU options

  # CPU configuration: 2 cores and 2 threads per core
  cpu_options {
    core_count       = 2
    threads_per_core = 2
  }

  tags = {
    Name = "example-instance"
  }
}