provider "aws" {
  region = "us-west-2"
}

resource "aws_rds_cluster" "mysql_cluster" {
  cluster_identifier        = "mysql-cluster-example"
  engine                    = "mysql"
  db_cluster_instance_class = "db.r6gd.xlarge"
  storage_type              = "io1"
  allocated_storage         = 100
  iops                      = 1000
  availability_zones        = ["us-west-2a", "us-west-2b", "us-west-2c"]
  master_username           = "admin"
  master_password           = "securepassword123"
  backup_retention_period   = 7
  preferred_backup_window   = "07:00-09:00"
  preferred_maintenance_window = "sun:05:00-sun:09:00"
  deletion_protection       = true

  tags = {
    Environment = "Production"
    Project     = "MySQLCluster"
  }
}