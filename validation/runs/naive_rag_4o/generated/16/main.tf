provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "ec2_eb_profile1" {
  name = "ec2_eb_profile1"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action    = "sts:AssumeRole",
        Effect    = "Allow",
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_instance_profile" "ec2_eb_profile1" {
  name = "ec2_eb_profile1"
  role = aws_iam_role.ec2_eb_profile1.name
}

resource "aws_db_subnet_group" "db_subnet_group" {
  name       = "db-subnet-group"
  subnet_ids = ["subnet-12345678", "subnet-87654321"] # Replace with actual subnet IDs

  tags = {
    Name = "db-subnet-group"
  }
}

resource "aws_db_instance" "my_db" {
  identifier              = "my-db-instance"
  allocated_storage       = 20
  engine                  = "mysql"
  engine_version          = "8.0"
  instance_class          = "db.t3.micro"
  username                = "admin"
  password                = "password123" # Replace with a secure password
  db_name                 = "my_db"
  backup_retention_period = 7
  backup_window           = "09:00-09:30"
  db_subnet_group_name    = aws_db_subnet_group.db_subnet_group.name
  vpc_security_group_ids  = ["sg-12345678"] # Replace with actual security group ID
  blue_green_update {
    enabled = true
  }
  tags = {
    Name = "my-db-instance"
  }
}

resource "aws_db_snapshot" "db_snapshot" {
  db_instance_identifier = aws_db_instance.my_db.identifier
  db_snapshot_identifier = "my-db-snapshot"
}

resource "aws_elastic_beanstalk_application" "my_app" {
  name = "my-app"

  tags = {
    Name = "my-app"
  }
}

resource "aws_elastic_beanstalk_environment" "blue_green_env" {
  name                = "blue-green-env"
  application         = aws_elastic_beanstalk_application.my_app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8" # Replace with your desired stack

  setting {
    namespace = "aws:elasticbeanstalk:environment"
    name      = "EnvironmentType"
    value     = "LoadBalanced"
  }

  setting {
    namespace = "aws:elasticbeanstalk:command"
    name      = "DeploymentPolicy"
    value     = "Immutable"
  }

  tags = {
    Name = "blue-green-env"
  }
}