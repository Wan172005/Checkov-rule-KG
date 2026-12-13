provider "aws" {
  region = "us-east-1"
}

resource "aws_rds_cluster" "mysql_cluster" {
  cluster_identifier        = "mysql-cluster"
  availability_zones        = ["us-east-1a", "us-east-1b", "us-east-1c"]
  engine                    = "mysql"
  db_cluster_instance_class = "db.r6gd.xlarge"
  storage_type              = "io1"
  allocated_storage         = 100
  iops                      = 1000
  master_username           = "admin"
  master_password           = "securepassword123" # Ensure this meets AWS password requirements
  backup_retention_period   = 7
  apply_immediately         = true
  storage_encrypted         = true

  tags = {
    Name        = "MySQLCluster"
    Environment = "Production"
  }
}