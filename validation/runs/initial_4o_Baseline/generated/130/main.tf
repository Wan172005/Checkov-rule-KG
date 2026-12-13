provider "aws" {
  region = "us-west-2"
}

resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "private_subnet_1" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-west-2a"
}

resource "aws_subnet" "private_subnet_2" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-west-2b"
}

resource "aws_efs_file_system" "shared_storage" {
  performance_mode = "generalPurpose"
}

resource "aws_efs_mount_target" "mount_target_1" {
  file_system_id = aws_efs_file_system.shared_storage.id
  subnet_id      = aws_subnet.private_subnet_1.id
}

resource "aws_efs_mount_target" "mount_target_2" {
  file_system_id = aws_efs_file_system.shared_storage.id
  subnet_id      = aws_subnet.private_subnet_2.id
}

resource "aws_iam_role" "ec2_role" {
  name = "ec2_efs_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Effect    = "Allow"
        Sid       = "
      },
    ]
  })
}

resource "aws_iam_policy_attachment" "ec2_efs_attachment" {
  name       = "ec2-efs-policy-attachment"
  roles      = [aws_iam_role.ec2_role.name]
  policy_arn = "arn:aws:iam::aws:policy/AmazonElasticFileSystemFullAccess"
}

resource "aws_launch_configuration" "app" {
  name          = "app-launch-configuration"
  image_id      = "ami-0c55b159cbfafe1f0" # Latest Amazon Linux 2 AMI in us-west-2
  instance_type = "t2.micro"
  iam_instance_profile = aws_iam_role.ec2_role.name

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_autoscaling_group" "app_asg" {
  launch_configuration = aws_launch_configuration.app.id
  min_size            = 2
  max_size            = 2
  desired_capacity    = 2
  vpc_zone_identifier = [aws_subnet.private_subnet_1.id, aws_subnet.private_subnet_2.id]

  tag {
    key                 = "Name"
    value               = "ec2-instance"
    propagate_at_launch = true
  }
}