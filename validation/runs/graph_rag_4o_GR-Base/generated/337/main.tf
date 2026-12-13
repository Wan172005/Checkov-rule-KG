provider "aws" {
  region = "us-west-2"
}

resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "public_subnet_a" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-west-2a"
  map_public_ip_on_launch = true
}

resource "aws_subnet" "public_subnet_b" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "us-west-2b"
  map_public_ip_on_launch = true
}

resource "aws_security_group" "rds_sg" {
  vpc_id = aws_vpc.main.id

  ingress {
    from_port   = 5432
    to_port     = 5432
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

resource "aws_db_instance" "postgresql_instance" {
  allocated_storage      = 500
  db_name                = "airbyte_test_db"
  engine                 = "postgres"
  engine_version         = "15.2"
  instance_class         = "db.t3.medium"
  username               = "airbyte_user"
  password               = "securepassword123"
  publicly_accessible    = true
  vpc_security_group_ids = [aws_security_group.rds_sg.id]
  db_subnet_group_name   = aws_db_subnet_group.public_subnets.name
  backup_retention_period = 7
  auto_minor_version_upgrade = true
  skip_final_snapshot    = true
  deletion_protection    = false
}

resource "aws_db_subnet_group" "public_subnets" {
  name       = "public-subnet-group"
  subnet_ids = [aws_subnet.public_subnet_a.id, aws_subnet.public_subnet_b.id]

  tags = {
    Name = "PublicSubnetGroup"
  }
}

output "db_endpoint" {
  value = aws_db_instance.postgresql_instance.endpoint
}

output "db_username" {
  value = aws_db_instance.postgresql_instance.username
}

output "db_name" {
  value = aws_db_instance.postgresql_instance.db_name
}