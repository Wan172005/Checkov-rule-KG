provider "aws" {
  region = "us-west-2"
}

# Route 53 Hosted Zone
resource "aws_route53_zone" "my_domain" {
  name = "example.com"
}

# Elastic Beanstalk Application
resource "aws_elastic_beanstalk_application" "myenv" {
  name = "myenv"
}

# IAM Role for Elastic Beanstalk EC2 Instances
resource "aws_iam_role" "eb_ec2_role" {
  name = "eb_ec2_role"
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

resource "aws_iam_instance_profile" "eb_ec2_profile1" {
  name = "eb_ec2_profile1"
  role = aws_iam_role.eb_ec2_role.name
}

# Elastic Beanstalk Environment
resource "aws_elastic_beanstalk_environment" "myenv" {
  name                = "myenv-env"
  application         = aws_elastic_beanstalk_application.myenv.name
  solution_stack_name = "64bit Amazon Linux 2 v3.4.6 running Python 3.8"

  setting {
    namespace = "aws:autoscaling:launchconfiguration"
    name      = "IamInstanceProfile"
    value     = aws_iam_instance_profile.eb_ec2_profile1.name
  }

  setting {
    namespace = "aws:elasticbeanstalk:environment"
    name      = "EnvironmentType"
    value     = "SingleInstance"
  }
}

# RDS Database
resource "aws_db_instance" "myapp_db" {
  identifier              = "myapp-db"
  allocated_storage       = 20
  engine                  = "mysql"
  engine_version          = "8.0"
  instance_class          = "db.t3.micro"
  username                = "admin"
  password                = "securepassword123"
  db_name                 = "myapp_db"
  publicly_accessible     = false
  skip_final_snapshot     = true
  storage_encrypted       = true
  vpc_security_group_ids  = [aws_security_group.rds_sg.id]
  db_subnet_group_name    = aws_db_subnet_group.myapp_subnet.name
}

# RDS Subnet Group
resource "aws_db_subnet_group" "myapp_subnet" {
  name       = "myapp-subnet-group"
  subnet_ids = [aws_subnet.public_subnet1.id, aws_subnet.public_subnet2.id]
}

# Security Group for RDS
resource "aws_security_group" "rds_sg" {
  name_prefix = "rds-sg-"

  ingress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Route 53 Alias Record for Elastic Beanstalk
resource "aws_route53_record" "myenv_alias" {
  zone_id = aws_route53_zone.my_domain.zone_id
  name    = "myenv.example.com"
  type    = "A"

  alias {
    name                   = aws_elastic_beanstalk_environment.myenv.endpoint_url
    zone_id                = aws_elastic_beanstalk_environment.myenv.endpoint_zone_id
    evaluate_target_health = true
  }
}