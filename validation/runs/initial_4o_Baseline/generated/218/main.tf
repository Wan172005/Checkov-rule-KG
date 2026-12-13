provider "aws" {
  region = "us-east-1"
}

resource "aws_db_subnet_group" "mysql_subnet_group" {
  name       = "mysql-subnet-group"
  subnet_ids = ["subnet-12345678", "subnet-87654321", "subnet-11223344"] # Example subnet IDs
}

resource "aws_rds_cluster" "mysql_cluster" {
  cluster_identifier      = "mysql-cluster"
  engine                 = "mysql"
  engine_version         = "8.0"
  master_username        = "admin"
  master_password        = "P@ssword123!" # Change this to a secure password
  db_subnet_group_name   = aws_db_subnet_group.mysql_subnet_group.name
  skip_final_snapshot    = true
  
  storage_encrypted       = true
  allocated_storage       = 100
}

resource "aws_rds_cluster_instance" "mysql_instance" {
  count                = 3
  cluster_identifier   = aws_rds_cluster.mysql_cluster.id
  instance_class      = "db.t3.medium"
  engine              = "mysql"
  allocated_storage    = 100
  
  availability_zone    = element(["us-east-1a", "us-east-1b", "us-east-1c"], count.index)
}