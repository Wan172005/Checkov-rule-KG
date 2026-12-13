provider "aws" {
  region = "us-west-2"
}

resource "aws_rds_cluster" "mysql_cluster" {
  cluster_identifier        = "mysql-cluster-example"
  engine                    = "mysql"
  engine_version            = "8.0.mysql_aurora.3.02.0" # Specify a valid MySQL Aurora version
  availability_zones        = ["us-west-2a", "us-west-2b", "us-west-2c"]
  db_cluster_instance_class = "db.r6g.large"
  allocated_storage         = 100
  storage_type              = "io1"
  iops                      = 1000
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

resource "aws_rds_cluster_instance" "mysql_cluster_instances" {
  count                     = 3
  identifier                = "mysql-cluster-instance-${count.index + 1}"
  cluster_identifier        = aws_rds_cluster.mysql_cluster.id
  instance_class            = "db.r6g.large"
  engine                    = aws_rds_cluster.mysql_cluster.engine
  engine_version            = aws_rds_cluster.mysql_cluster.engine_version
  publicly_accessible       = false
  db_subnet_group_name      = aws_rds_cluster.mysql_cluster.db_subnet_group_name
  apply_immediately         = true

  tags = {
    Environment = "Production"
    Project     = "MySQLCluster"
  }
}