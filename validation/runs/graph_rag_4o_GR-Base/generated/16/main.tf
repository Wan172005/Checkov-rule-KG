provider "aws" {
  region = "us-east-1"
}

# IAM Role and Instance Profile for Elastic Beanstalk
resource "aws_iam_role" "ec2_eb_role" {
  name               = "ec2_eb_role"
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Effect": "Allow",
      "Principal": {
        "Service": "ec2.amazonaws.com"
      }
    }
  ]
}
EOF
}

resource "aws_iam_instance_profile" "ec2_eb_profile1" {
  name = "ec2_eb_profile1"
  role = aws_iam_role.ec2_eb_role.name
}

# RDS Database Instance
resource "aws_db_instance" "my_db" {
  allocated_storage    = 20
  db_name              = "my_db"
  engine               = "mysql"
  engine_version       = "8.0"
  instance_class       = "db.t3.micro"
  username             = "admin"
  password             = "securepassword123"
  parameter_group_name = "default.mysql8.0"
  skip_final_snapshot  = false
  backup_retention_period = 7
  publicly_accessible  = false
  vpc_security_group_ids = [aws_security_group.rds_sg.id]
}

# Security Group for RDS
resource "aws_security_group" "rds_sg" {
  name        = "rds-security-group"
  description = "Allow access to RDS from Elastic Beanstalk environments"

  ingress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Replace with specific CIDR blocks for your Elastic Beanstalk environments
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Elastic Beanstalk Application
resource "aws_elastic_beanstalk_application" "app" {
  name        = "blue-green-app"
  description = "Application for blue/green deployment"
}

# Elastic Beanstalk Environment - Blue
resource "aws_elastic_beanstalk_environment" "blue_env" {
  name                = "blue-environment"
  application         = aws_elastic_beanstalk_application.app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
  tags = {
    Environment = "Blue"
  }
}

# Elastic Beanstalk Environment - Green
resource "aws_elastic_beanstalk_environment" "green_env" {
  name                = "green-environment"
  application         = aws_elastic_beanstalk_application.app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
  tags = {
    Environment = "Green"
  }
}

# Snapshot of the RDS Database
resource "aws_db_snapshot" "db_snapshot" {
  db_instance_identifier = aws_db_instance.my_db.id
  db_snapshot_identifier = "my-db-snapshot"
}