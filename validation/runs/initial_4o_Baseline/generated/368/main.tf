provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_database" "mysql_db" {
  cluster_name = "my-mysql-db"
  user_name    = "admin"
  password     = "MySecureP@ssw0rd"
  engine       = "MySQL"
  bundle_id    = "micro_1_0"
  availability_zone = "us-east-1a"

  backup_retention_enabled = true
  backup_window = "16:00-16:30"
  maintenance_window = "Tue:17:00-17:30"
}

resource "aws_iam_role" "lightsail_role" {
  name               = "lightsailDatabaseRole"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Principal = {
        Service = "lightsail.amazonaws.com"
      }
      Effect = "Allow"
      Sid    = "
    }]
  })
}