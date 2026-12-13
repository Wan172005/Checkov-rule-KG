provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "eb_ec2_role" {
  name = "eb_ec2_role"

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
      }
    ]
  })
}

resource "aws_iam_instance_profile" "eb_ec2_profile" {
  name = "eb_ec2_profile"
  role = aws_iam_role.eb_ec2_role.name
}

resource "aws_db_instance" "my_db1" {
  identifier              = "my-db1"
  allocated_storage        = 20
  storage_type            = "gp2"
  engine                 = "mysql"
  engine_version          = "8.0"
  instance_class          = "db.t3.micro"
  name                    = "mydatabase"
  username                = "admin"
  password                = "password123"
  db_subnet_group_name    = aws_db_subnet_group.default.name
  vpc_security_group_ids  = [aws_security_group.default.id]
  skip_final_snapshot     = true
}

resource "aws_db_subnet_group" "default" {
  name       = "default"
  subnet_ids = aws_subnet.default[*].id
}

resource "aws_security_group" "default" {
  name        = "default"
  description = "Allow access to the RDS database"
  vpc_id      = aws_vpc.default.id
}

resource "aws_vpc" "default" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "default" {
  count         = 2
  vpc_id        = aws_vpc.default.id
  cidr_block    = "10.0.${count.index}.0/24"
  availability_zone = element(data.aws_availability_zones.available.names, count.index)
}

data "aws_availability_zones" "available" {}

resource "aws_elastic_beanstalk_application" "default" {
  name = "my-application"
}

resource "aws_elastic_beanstalk_environment" "default" {
  name                = "my-environment"
  application         = aws_elastic_beanstalk_application.default.name
  solution_stack      = "64bit Amazon Linux 2 v5.4.2 running Python 3.8"
  
  settings = [
    {
      namespace = "aws:autoscaling:launchconfiguration"
      option_name = "IamInstanceProfile"
      value = aws_iam_instance_profile.eb_ec2_profile.name
    },
    {
      namespace = "aws:autoscaling:trigger"
      option_name = "MinSize"
      value = "1"
    },
    {
      namespace = "aws:autoscaling:trigger"
      option_name = "MaxSize"
      value = "4"
    },
    {
      namespace = "aws:autoscaling:trigger"
      option_name = "MeasureName"
      value = "CPUUtilization"
    },
    {
      namespace = "aws:autoscaling:trigger"
      option_name = "Statistic"
      value = "Average"
    },
    {
      namespace = "aws:autoscaling:trigger"
      option_name = "Unit"
      value = "Percent"
    },
    {
      namespace = "aws:autoscaling:trigger"
      option_name = "BreachThreshold"
      value = "75"
    },
    {
      namespace = "aws:autoscaling:trigger"
      option_name = "Cooldown"
      value = "300"
    }
  ]
}