provider "aws" {
  region = "us-east-1"
}

# IAM Role for RDS Instance Profile
resource "aws_iam_role" "rds_instance_role" {
  name               = "ec2_eb_profile1"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}

# IAM Instance Profile for RDS
resource "aws_iam_instance_profile" "rds_instance_profile" {
  name = "ec2_eb_profile1"
  role = aws_iam_role.rds_instance_role.name
}

# RDS Database Instance
resource "aws_db_instance" "my_db_instance" {
  allocated_storage       = 20
  instance_class          = "db.t3.micro"
  engine                  = "mysql"
  engine_version          = "8.0.28"
  username                = "admin"
  password                = "securepassword123"
  db_name                 = "my_db"
  custom_iam_instance_profile = aws_iam_instance_profile.rds_instance_profile.name
  backup_retention_period = 7
  skip_final_snapshot     = false
  final_snapshot_identifier = "my-db-final-snapshot"
  publicly_accessible     = false
  storage_type            = "gp2"
  tags = {
    Name = "my-db-instance"
  }
}

# Elastic Beanstalk Application
resource "aws_elastic_beanstalk_application" "my_app" {
  name        = "my-eb-app"
  description = "Elastic Beanstalk application for blue/green deployment"
}

# Elastic Beanstalk Environment
resource "aws_elastic_beanstalk_environment" "my_env" {
  name                = "my-eb-env"
  application         = aws_elastic_beanstalk_application.my_app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"

  # Blue/Green Deployment Configuration
  blue_green_update {
    enabled = true
  }

  # Option settings to connect to the RDS database
  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "RDS_HOSTNAME"
    value     = aws_db_instance.my_db_instance.address
  }

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "RDS_PORT"
    value     = aws_db_instance.my_db_instance.port
  }

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "RDS_DB_NAME"
    value     = aws_db_instance.my_db_instance.db_name
  }

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "RDS_USERNAME"
    value     = aws_db_instance.my_db_instance.username
  }

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "RDS_PASSWORD"
    value     = aws_db_instance.my_db_instance.password
  }

  tags = {
    Environment = "blue-green"
  }
}