provider "aws" {
  region = "us-east-1"
}

# IAM Role for Elastic Beanstalk
resource "aws_iam_role" "eb_role" {
  name               = "ec2_eb_profile1"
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

# IAM Policy Attachment for Elastic Beanstalk Role
resource "aws_iam_role_policy_attachment" "eb_role_policy" {
  role       = aws_iam_role.eb_role.name
  policy_arn = "arn:aws:iam::aws:policy/AWSElasticBeanstalkFullAccess"
}

# IAM Instance Profile for Elastic Beanstalk
resource "aws_iam_instance_profile" "eb_instance_profile" {
  name = "ec2_eb_profile1"
  role = aws_iam_role.eb_role.name
}

# RDS Database Instance
resource "aws_db_instance" "my_db_instance" {
  identifier              = "my-db-instance"
  allocated_storage       = 20
  engine                  = "mysql"
  engine_version          = "8.0"
  instance_class          = "db.t3.micro"
  username                = "admin"
  password                = "securepassword123"
  db_name                 = "my_db"
  publicly_accessible     = false
  skip_final_snapshot     = false
  backup_retention_period = 7
  apply_immediately       = true
}

# RDS Database Snapshot
resource "aws_db_snapshot" "my_db_snapshot" {
  db_instance_identifier = aws_db_instance.my_db_instance.identifier
  db_snapshot_identifier = "my-db-snapshot"
}

# Elastic Beanstalk Application
resource "aws_elastic_beanstalk_application" "my_app" {
  name        = "my-app"
  description = "Elastic Beanstalk application for blue/green deployment"
}

# Elastic Beanstalk Application Version
resource "aws_elastic_beanstalk_application_version" "my_app_version" {
  application = aws_elastic_beanstalk_application.my_app.name
  version_label = "v1"
  bucket        = "my-app-bucket"
  key           = "app.zip"
}

# Elastic Beanstalk Environment with Blue/Green Deployment
resource "aws_elastic_beanstalk_environment" "my_env" {
  name                = "my-env"
  application         = aws_elastic_beanstalk_application.my_app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
  version_label       = aws_elastic_beanstalk_application_version.my_app_version.version_label

  setting {
    namespace = "aws:elasticbeanstalk:environment"
    name      = "EnvironmentType"
    value     = "LoadBalanced"
  }

  setting {
    namespace = "aws:elasticbeanstalk:environment:process:bluegreenupdate"
    name      = "Enabled"
    value     = "true"
  }

  setting {
    namespace = "aws:elasticbeanstalk:environment:process:bluegreenupdate"
    name      = "DeploymentPolicy"
    value     = "AllAtOnce"
  }

  setting {
    namespace = "aws:elasticbeanstalk:environment:process:bluegreenupdate"
    name      = "TerminateOldInstancesAfterDeployment"
    value     = "true"
  }

  tags = {
    Name = "ElasticBeanstalkEnvironment"
  }
}