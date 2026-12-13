provider "aws" {
  region = "us-west-2"
}

resource "aws_rds_cluster" "default" {
  cluster_identifier      = "aurora-mysql-cluster"
  engine                 = "aurora-mysql"
  master_username        = var.db_username
  master_password        = var.db_password
  database_name          = "mydatabase"
  skip_final_snapshot    = true

  tags = {
    Name = "Aurora MySQL Cluster"
  }
}

resource "aws_rds_cluster_instance" "default" {
  count              = 2
  cluster_identifier = aws_rds_cluster.default.id
  instance_class    = "db.r5.large"
  engine            = "aurora-mysql"
  
  tags = {
    Name = "Aurora MySQL Instance ${count.index + 1}"
  }
}

variable "db_username" {
  description = "The database admin account username"
  default     = "admin"
}

variable "db_password" {
  description = "The database admin account password"
  type        = string
  sensitive   = true
  default     = "P@ssw0rd123"
}