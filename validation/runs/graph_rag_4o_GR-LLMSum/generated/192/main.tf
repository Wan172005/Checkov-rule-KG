# Configure the AWS provider
provider "aws" {
  region = "us-west-2"
}

# Create an EC2 Placement Group with clustering strategy
resource "aws_placement_group" "cluster_pg" {
  name     = "clustered-placement-group"
  strategy = "cluster"
}

# Create a Security Group for the EC2 instances
resource "aws_security_group" "ec2_sg" {
  name        = "ec2-security-group"
  description = "Allow SSH and HTTP access"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "ec2-security-group"
  }
}

# Create a Launch Template for the EC2 instances
resource "aws_launch_template" "ec2_lt" {
  name          = "ec2-launch-template"
  image_id      = "ami-0c55b159cbfafe1f0" # Amazon Linux 2 AMI (replace with a valid AMI ID for your region)
  instance_type = "t3.micro"
  key_name      = "my-key-pair" # Replace with your key pair name

  network_interfaces {
    associate_public_ip_address = true
    security_groups             = [aws_security_group.ec2_sg.id]
  }

  placement {
    group_name = aws_placement_group.cluster_pg.name
  }

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = "Clustered-Instance"
    }
  }
}

# Create 3 EC2 instances using the Launch Template
resource "aws_instance" "clustered_instances" {
  count           = 3
  ami             = aws_launch_template.ec2_lt.image_id
  instance_type   = aws_launch_template.ec2_lt.instance_type
  key_name        = aws_launch_template.ec2_lt.key_name
  placement_group = aws_placement_group.cluster_pg.name
  vpc_security_group_ids = [aws_security_group.ec2_sg.id]

  tags = {
    Name = "Clustered-Instance-${count.index + 1}"
  }
}