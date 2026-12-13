provider "aws" {
  region = "us-west-2"
}

resource "aws_redshift_cluster" "example" {
  cluster_identifier        = "example-cluster"
  node_type                 = "dc2.large"
  master_username           = "adminuser"
  master_password           = "AdminPassword123"
  cluster_type              = "multi-node"
  number_of_nodes           = 2
  database_name             = "exampledb"
  port                      = 5439
  skip_final_snapshot       = true
}

resource "aws_redshift_endpoint_authorization" "example" {
  cluster_identifier = aws_redshift_cluster.example.cluster_identifier
  account_id        = "012345678910"
}