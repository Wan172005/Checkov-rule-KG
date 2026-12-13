provider "aws" {
  region = "us-west-2"
}

resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "MainVPC"
  }
}

resource "aws_subnet" "public_1" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.1.0/24"
  map_public_ip_on_launch = true
  availability_zone = "us-west-2a"

  tags = {
    Name = "PublicSubnet1"
  }
}

resource "aws_subnet" "public_2" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.2.0/24"
  map_public_ip_on_launch = true
  availability_zone = "us-west-2b"

  tags = {
    Name = "PublicSubnet2"
  }
}

resource "aws_db_subnet_group" "rds_subnet_group" {
  name       = "rds-public-subnet-group"
  subnet_ids = [aws_subnet.public_1.id, aws_subnet.public_2.id]

  tags = {
    Name = "RDSSubnetGroup"
  }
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

  tags = {
    Name = "RDSSecurityGroup"
  }
}

data "aws_iam_policy_document" "monitoring_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["monitoring.rds.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "rds_monitoring_role" {
  name               = "RDSMonitoringRole"
  assume_role_policy = data.aws_iam_policy_document.monitoring_policy.json

  tags = {
    Name = "RDSMonitoringRole"
  }
}

resource "aws_db_instance" "postgresql_instance" {
  identifier                  = "airbyte-postgresql-test"
  instance_class              = "db.t3.medium"
  allocated_storage           = 500
  engine                      = "postgres"
  engine_version              = "15.2"
  username                    = "airbyte_user"
  password                    = "securepassword123"
  db_subnet_group_name        = aws_db_subnet_group.rds_subnet_group.name
  vpc_security_group_ids      = [aws_security_group.rds_sg.id]
  publicly_accessible         = true
  backup_retention_period     = 7
  auto_minor_version_upgrade  = true
  monitoring_interval         = 60
  monitoring_role_arn         = aws_iam_role.rds_monitoring_role.arn
  apply_immediately           = true
  storage_encrypted           = true

  tags = {
    Name = "AirbytePostgreSQLInstance"
  }
}