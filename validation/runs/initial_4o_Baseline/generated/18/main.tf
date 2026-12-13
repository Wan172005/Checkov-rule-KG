provider "aws" {
  region = "us-west-2"
}

resource "aws_vpc" "web_app_vpc" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "public_subnet" {
  vpc_id                  = aws_vpc.web_app_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-west-2a"
  map_public_ip_on_launch = true
}

resource "aws_subnet" "private_subnet" {
  vpc_id            = aws_vpc.web_app_vpc.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-west-2a"
}

resource "aws_internet_gateway" "web_app_igw" {
  vpc_id = aws_vpc.web_app_vpc.id
}

resource "aws_route_table" "public_route_table" {
  vpc_id = aws_vpc.web_app_vpc.id
}

resource "aws_route" "public_route" {
  route_table_id         = aws_route_table.public_route_table.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.web_app_igw.id
}

resource "aws_route_table_association" "public_subnet_association" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_route_table.id
}

resource "aws_security_group" "web_app_sg" {
  vpc_id = aws_vpc.web_app_vpc.id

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
}

resource "aws_iam_role" "elastic_beanstalk_role" {
  name = "ElasticBeanstalkRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Principal = {
          Service = "elasticbeanstalk.amazonaws.com"
        }
        Effect    = "Allow"
        Sid       = "
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "beanstalk_attch" {
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSElasticBeanstalkEnhancedHealth"
  role       = aws_iam_role.elastic_beanstalk_role.name
}

resource "aws_db_instance" "web_app_db" {
  identifier              = "webappdb"
  engine                 = "mysql"
  engine_version         = "8.0"
  instance_class         = "db.t2.micro"
  allocated_storage       = 20
  db_subnet_group_name   = aws_db_subnet_group.web_app_db_subnet_group.name
  vpc_security_group_ids  = [aws_security_group.web_app_sg.id]
  username               = "admin"
  password               = "password123!"
  skip_final_snapshot    = true
}

resource "aws_db_subnet_group" "web_app_db_subnet_group" {
  name       = "web-app-db-subnet-group"
  subnet_ids = [aws_subnet.private_subnet.id]

  tags = {
    Name = "WebAppDBSubnetGroup"
  }
}

resource "aws_elastic_beanstalk_application" "web_app" {
  name = "WebApplication"
}

resource "aws_elastic_beanstalk_environment" "web_env" {
  application = aws_elastic_beanstalk_application.web_app.id
  name        = "WebAppEnv"

  setting {
    namespace = "aws:beanstalk:environment"
    name      = "EnvironmentType"
    value     = "LoadBalanced"
  }
}