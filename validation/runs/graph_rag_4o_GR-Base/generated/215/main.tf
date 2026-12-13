provider "aws" {
  region = "us-west-2"
}

resource "aws_rds_cluster" "aurora_mysql_cluster" {
  cluster_identifier      = "aurora-mysql-cluster"
  engine                  = "aurora-mysql"
  engine_version          = "5.7.mysql_aurora.2.03.2"
  availability_zones      = ["us-west-2a", "us-west-2b", "us-west-2c"]
  database_name           = "mydb"
  master_username         = "admin"
  master_password         = "securepassword123"
  backup_retention_period = 7
  preferred_backup_window = "07:00-09:00"
  skip_final_snapshot     = true
  storage_encrypted       = true
  deletion_protection     = false
  tags = {
    Environment = "production"
    Project     = "aurora-cluster"
  }
}

resource "aws_rds_cluster_instance" "aurora_instance" {
  count               = 2
  identifier          = "aurora-instance-${count.index + 1}"
  cluster_identifier  = aws_rds_cluster.aurora_mysql_cluster.id
  instance_class      = "db.r5.large"
  engine              = aws_rds_cluster.aurora_mysql_cluster.engine
  engine_version      = aws_rds_cluster.aurora_mysql_cluster.engine_version
  publicly_accessible = false
  tags = {
    Environment = "production"
    Project     = "aurora-cluster"
  }
}