provider "aws" {
  region = "us-west-2"
}

resource "aws_rds_cluster" "mysql_cluster" {
  cluster_identifier        = "mysql-cluster-example"
  engine                    = "mysql"
  engine_version            = "8.0.mysql_aurora.3.03.0" # Specify a valid MySQL Aurora version
  availability_zones        = ["us-west-2a", "us-west-2b", "us-west-2c"]
  db_cluster_instance_class = "db.r6g.large"
  storage_type              = "io1"
  allocated_storage         = 100
  iops                      = 1000
  master_username           = "admin"
  master_password           = "securepassword123"
  backup_retention_period   = 7
  preferred_backup_window   = "07:00-09:00"
  preferred_maintenance_window = "sun:05:00-sun:06:00"
  skip_final_snapshot       = true
  deletion_protection       = false

  tags = {
    Name = "MySQLCluster"
    Env  = "Production"
  }
}