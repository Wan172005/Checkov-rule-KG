provider "aws" {
  region = "us-east-1"
}

provider "kubernetes" {
  host                   = aws_eks_cluster.example.endpoint
  cluster_ca_certificate = base64decode(aws_eks_cluster.example.certificate_authority[0].data)
  token                  = data.aws_eks_cluster_auth.example.token
}

# Data source to retrieve EKS cluster authentication token
data "aws_eks_cluster_auth" "example" {
  name = aws_eks_cluster.example.name
}

# IAM Role for EKS Fargate Profile
resource "aws_iam_role" "fargate_profile" {
  name = "eks-fargate-profile-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "eks-fargate-pods.amazonaws.com"
        }
      }
    ]
  })
}

# Attach the AmazonEKSFargatePodExecutionRolePolicy to the IAM Role
resource "aws_iam_role_policy_attachment" "fargate_policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSFargatePodExecutionRolePolicy"
  role       = aws_iam_role.fargate_profile.name
}

# EKS Cluster (Assuming it already exists)
resource "aws_eks_cluster" "example" {
  name = "example-cluster"

  role_arn = aws_iam_role.cluster.arn
  version  = "1.24"

  vpc_config {
    subnet_ids = [
      aws_subnet.az1.id,
      aws_subnet.az2.id
    ]
  }
}

# EKS Fargate Profile
resource "aws_eks_fargate_profile" "example" {
  cluster_name         = aws_eks_cluster.example.name
  fargate_profile_name = "kube-system-profile"
  pod_execution_role_arn = aws_iam_role.fargate_profile.arn

  subnet_ids = [
    aws_subnet.az1.id,
    aws_subnet.az2.id
  ]

  selector {
    namespace = "kube-system"
  }
}

# Null Resource to Patch coredns Deployment
resource "null_resource" "patch_coredns" {
  provisioner "local-exec" {
    command = <<EOT
      kubectl --server=${aws_eks_cluster.example.endpoint} \
              --certificate-authority=${base64decode(aws_eks_cluster.example.certificate_authority[0].data)} \
              --token=$(aws eks get-token --cluster-name ${aws_eks_cluster.example.name} --region us-east-1 | jq -r '.status.token') \
              -n kube-system patch deployment coredns -p '{"spec": {"template": {"spec": {"nodeSelector": {"kubernetes.io/os": "linux"}}}}}'
    EOT
  }

  depends_on = [aws_eks_fargate_profile.example]
}

# Subnets (Assuming they already exist and are tagged appropriately)
resource "aws_subnet" "az1" {
  id = "subnet-0123456789abcdef0"
}

resource "aws_subnet" "az2" {
  id = "subnet-abcdef01234567890"
}

# IAM Role for EKS Cluster (Assuming it already exists)
resource "aws_iam_role" "cluster" {
  name = "eks-cluster-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "eks.amazonaws.com"
        }
      }
    ]
  })
}