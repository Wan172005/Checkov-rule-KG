provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "eb_role" {
  name = "eb_ec2_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = {
        Service = "elasticbeanstalk.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_instance_profile" "eb_ec2_profile" {
  name = "eb_ec2_profile"
  role = aws_iam_role.eb_role.name
}

resource "aws_db_instance" "prod_db" {
  identifier              = "prod-db"
  allocated_storage        = 20
  engine                 = "mysql"
  engine_version          = "8.0"
  instance_class          = "db.t3.micro"
  name                    = "prod_db"
  username                = "admin"
  password                = "Password123!"
  db_subnet_group_name    = aws_db_subnet_group.main.name
  vpc_security_group_ids   = [aws_security_group.db_sg.id]
  skip_final_snapshot     = true
}

resource "aws_db_instance" "staging_db" {
  identifier              = "staging-db"
  allocated_storage        = 20
  engine                 = "mysql"
  engine_version          = "8.0"
  instance_class          = "db.t3.micro"
  name                    = "staging_db"
  username                = "admin"
  password                = "Password123!"
  db_subnet_group_name    = aws_db_subnet_group.main.name
  vpc_security_group_ids   = [aws_security_group.db_sg.id]
  skip_final_snapshot     = true
}

resource "aws_security_group" "db_sg" {
  name        = "db_security_group"
  description = "Allow DB access"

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

resource "aws_beanstalk_application" "app" {
  name = "my-beanstalk-app"
}

resource "aws_beanstalk_environment" "production" {
  name                = "production-environment"
  application         = aws_beanstalk_application.app.name
  solution_stack_name = "64bit Amazon Linux 2 v5.4.0 running Python 3.8"
  settings = [
    {
      namespace = "aws:elasticbeanstalk:environment"
      option_name = "InstanceProfile"
      value = aws_iam_instance_profile.eb_ec2_profile.name
    }
  ]
}

resource "aws_beanstalk_environment" "staging" {
  name                = "staging-environment"
  application         = aws_beanstalk_application.app.name
  solution_stack_name = "64bit Amazon Linux 2 v5.4.0 running Python 3.8"
  settings = [
    {
      namespace = "aws:elasticbeanstalk:environment"
      option_name = "InstanceProfile"
      value = aws_iam_instance_profile.eb_ec2_profile.name
    }
  ]
}

resource "aws_db_subnet_group" "main" {
  name        = "main-db-subnet-group"
  subnet_ids  = [aws_subnet.subnet1.id, aws_subnet.subnet2.id]
  description = "Main DB subnet group"
}

resource "aws_subnet" "subnet1" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"
}

resource "aws_subnet" "subnet2" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-east-1b"
}

resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
}