provider "aws" {
  region = "us-west-2"
}

resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "subnet_a" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-west-2a"
}

resource "aws_subnet" "subnet_b" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-west-2b"
}

resource "aws_subnet" "subnet_c" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.3.0/24"
  availability_zone = "us-west-2c"
}

resource "aws_security_group" "rds_sg" {
  name        = "rds-security-group"
  description = "Allow database access"
  vpc_id      = aws_vpc.main.id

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

resource "aws_rds_cluster" "aurora_postgresql" {
  cluster_identifier      = "aurora-postgresql-cluster"
  engine                  = "aurora-postgresql"
  engine_version          = "13.6" # Example version, adjust as needed
  availability_zones      = ["us-west-2a", "us-west-2b", "us-west-2c"]
  database_name           = "mydb"
  master_username         = "admin"
  master_password         = "securepassword123"
  backup_retention_period = 7
  preferred_backup_window = "07:00-09:00"
  vpc_security_group_ids  = [aws_security_group.rds_sg.id]
}

resource "aws_rds_cluster_instance" "aurora_instance_1" {
  cluster_identifier = aws_rds_cluster.aurora_postgresql.id
  instance_class     = "db.r6g.large"
  engine             = aws_rds_cluster.aurora_postgresql.engine
}

resource "aws_rds_cluster_instance" "aurora_instance_2" {
  cluster_identifier = aws_rds_cluster.aurora_postgresql.id
  instance_class     = "db.r6g.large"
  engine             = aws_rds_cluster.aurora_postgresql.engine
}

resource "aws_rds_cluster_instance" "aurora_instance_3" {
  cluster_identifier = aws_rds_cluster.aurora_postgresql.id
  instance_class     = "db.r6g.large"
  engine             = aws_rds_cluster.aurora_postgresql.engine
}

output "rds_cluster_endpoint" {
  value = aws_rds_cluster.aurora_postgresql.endpoint
}

output "rds_cluster_reader_endpoint" {
  value = aws_rds_cluster.aurora_postgresql.reader_endpoint
}