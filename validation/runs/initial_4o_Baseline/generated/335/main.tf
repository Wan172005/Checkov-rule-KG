provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "airbyte_vpc" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "public_subnet_1" {
  vpc_id                  = aws_vpc.airbyte_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true
}

resource "aws_subnet" "public_subnet_2" {
  vpc_id                  = aws_vpc.airbyte_vpc.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "us-east-1b"
  map_public_ip_on_launch = true
}

resource "aws_security_group" "rds_security_group" {
  vpc_id = aws_vpc.airbyte_vpc.id

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # Modify this as per your access needs
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_db_instance" "airbyte_postgres" {
  allocated_storage    = 5
  engine              = "postgres"
  engine_version      = "15"
  instance_class      = "db.t3.micro"
  name                = "airbyte"
  username            = "airbyte_user"
  password            = "airbyte_password"  # Ensure to use a secure method for sensitive data
  db_subnet_group_name = aws_db_subnet_group.airbyte_subnet_group.name
  vpc_security_group_ids = [aws_security_group.rds_security_group.id]
  publicly_accessible  = true
  skip_final_snapshot  = true
}

resource "aws_db_subnet_group" "airbyte_subnet_group" {
  name       = "airbyte-subnet-group"
  subnet_ids = [aws_subnet.public_subnet_1.id, aws_subnet.public_subnet_2.id]
}

output "db_instance_endpoint" {
  value = aws_db_instance.airbyte_postgres.endpoint
}