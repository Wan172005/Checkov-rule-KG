provider "aws" {
  region = "us-west-2"
}

resource "aws_rds_cluster" "aurora_postgresql" {
  cluster_identifier      = "aurora-cluster"
  engine                 = "aurora-postgresql"
  engine_version         = "13.3"
  master_username        = "admin"
  master_password        = "SuperSecretPassword123"
  database_name          = "mydatabase"
  skip_final_snapshot    = true

  tags = {
    Name = "AuroraPostgreSQLCluster"
  }
}

resource "aws_rds_cluster_instance" "aurora_instance" {
  count              = 2
  cluster_identifier = aws_rds_cluster.aurora_postgresql.id
  instance_class    = "db.r5.large"
  engine            = aws_rds_cluster.aurora_postgresql.engine
  engine_version    = aws_rds_cluster.aurora_postgresql.engine_version

  tags = {
    Name = "AuroraInstance-${count.index + 1}"
  }
}

resource "aws_security_group" "aurora_sg" {
  name        = "aurora-sg"
  description = "Allow access to Aurora PostgreSQL"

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

resource "aws_rds_cluster_parameter_group" "aurora_pg" {
  name        = "aurora-pg-parameter-group"
  family      = "aurora-postgresql13"
  description = "Aurora PostgreSQL parameter group"

  parameter {
    name  = "max_connections"
    value = "200"
  }
}

resource "aws_rds_cluster" "aurora_postgresql" {
  # Use the defined parameter group
  db_cluster_parameter_group_name = aws_rds_cluster_parameter_group.aurora_pg.name

  # The existing configuration...
}