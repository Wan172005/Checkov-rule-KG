provider "aws" {
  region = "us-east-1"
}

resource "aws_rds_cluster" "mysql_cluster" {
  cluster_identifier        = "mysql-cluster-example"
  availability_zones        = ["us-east-1a", "us-east-1b", "us-east-1c"]
  engine                    = "mysql"
  db_cluster_instance_class = "db.m6g.xlarge"
  storage_type              = "io1"
  allocated_storage         = 100
  iops                      = 1000
  master_username           = "admin"
  master_password           = "securepassword123" # Ensure this meets AWS password requirements
  backup_retention_period   = 7
  preferred_backup_window   = "07:00-09:00"
  preferred_maintenance_window = "sun:10:00-sun:12:00"
  deletion_protection       = true
  storage_encrypted         = true
  kms_key_id                = aws_kms_key.rds_encryption_key.arn

  tags = {
    Name        = "MySQLCluster"
    Environment = "Production"
  }
}

resource "aws_kms_key" "rds_encryption_key" {
  description             = "KMS key for RDS cluster encryption"
  deletion_window_in_days = 30
  enable_key_rotation     = true

  tags = {
    Name        = "RDSClusterEncryptionKey"
    Environment = "Production"
  }
}