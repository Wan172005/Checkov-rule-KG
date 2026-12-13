provider "aws" {
  region = "us-west-2"
}

resource "aws_db_subnet_group" "default" {
  name       = "airbyte-db-subnet-group"
  subnet_ids = ["subnet-abcde123", "subnet-fghij456"] # Replace with your public subnet IDs

  tags = {
    Name = "Airbyte DB Subnet Group"
  }
}

resource "aws_rds_cluster" "default" {
  cluster_identifier      = "airbyte-cluster"
  engine                 = "postgres"
  engine_version         = "15"
  master_username        = "airbyte_user"
  master_password        = "strongpassword123" # Replace with a secure password
  database_name          = "airbyte_db"
  allocated_storage       = 500
  db_subnet_group_name   = aws_db_subnet_group.default.name
  skip_final_snapshot    = true

  storage_encrypted = true

  tags = {
    Name = "Airbyte RDS Instance"
  }
}

resource "aws_rds_cluster_instance" "default" {
  identifier              = "airbyte-instance"
  cluster_identifier      = aws_rds_cluster.default.id
  instance_class          = "db.t3.medium" # Modify as needed
  engine                 = "postgres"
  engine_version         = "15"
  publicly_accessible     = true
  db_subnet_group_name   = aws_db_subnet_group.default.name

  tags = {
    Name = "Airbyte RDS Instance"
  }
}