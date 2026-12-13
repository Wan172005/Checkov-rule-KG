provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "eb_vpc" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "eb_vpc"
  }
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.eb_vpc.id

  tags = {
    Name = "Internet Gateway"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.eb_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name = "Public Route Table"
  }
}

resource "aws_route_table_association" "public_association_1" {
  subnet_id      = aws_subnet.eb_subnet_public_1.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public_association_2" {
  subnet_id      = aws_subnet.eb_subnet_public_2.id
  route_table_id = aws_route_table.public.id
}

resource "aws_subnet" "eb_subnet_public_1" {
  vpc_id            = aws_vpc.eb_vpc.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"

  tags = {
    Name = "eb_subnet_public_1"
  }
}

resource "aws_subnet" "eb_subnet_public_2" {
  vpc_id            = aws_vpc.eb_vpc.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-east-1b"

  tags = {
    Name = "eb_subnet_public_2"
  }
}

resource "aws_security_group" "eb_env_sg" {
  vpc_id = aws_vpc.eb_vpc.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443
    to_port     = 443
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
    Name = "eb_env_sg"
  }
}

resource "aws_db_instance" "shared_rds" {
  identifier         = "shared-rds"
  engine             = "mysql"
  instance_class     = "db.t3.micro"
  allocated_storage   = 20
  storage_type       = "gp2"
  username           = "admin"
  password           = "Password123!"
  db_name            = "shared_rds"
  skip_final_snapshot = true
  vpc_security_group_ids = [aws_security_group.eb_env_sg.id]
  db_subnet_group_name = aws_db_subnet_group.shared_rds_subnet_group.name

  tags = {
    Name = "shared_rds"
  }
}

resource "aws_db_subnet_group" "shared_rds_subnet_group" {
  name       = "shared-rds-subnet-group"
  subnet_ids = [aws_subnet.eb_subnet_public_1.id, aws_subnet.eb_subnet_public_2.id]

  tags = {
    Name = "shared_rds_subnet_group"
  }
}

resource "aws_elastic_beanstalk_application" "app1" {
  name = "my-app-1"
}

resource "aws_elastic_beanstalk_environment" "env1" {
  name                = "my-env-1"
  application         = aws_elastic_beanstalk_application.app1.name
  solution_stack     = "64bit Amazon Linux 2 v3.2.0 running Apache"
  setting {
    namespace = "aws:elasticbeanstalk:environment"
    name      = "LoadBalancerType"
    value     = "application"
  }
  tier {
    type = "WebServer"
    version = "1.0"
  }
}

resource "aws_elastic_beanstalk_application" "app2" {
  name = "my-app-2"
}

resource "aws_elastic_beanstalk_environment" "env2" {
  name                = "my-env-2"
  application         = aws_elastic_beanstalk_application.app2.name
  solution_stack     = "64bit Amazon Linux 2 v3.2.0 running Apache"
  setting {
    namespace = "aws:elasticbeanstalk:environment"
    name      = "LoadBalancerType"
    value     = "application"
  }
  tier {
    type = "WebServer"
    version = "1.0"
  }
}