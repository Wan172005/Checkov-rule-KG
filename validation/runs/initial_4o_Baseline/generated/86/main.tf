provider "aws" {
  region = "us-east-1"
}

resource "aws_route53_zone" "my_zone" {
  name = "example.com"
}

resource "aws_route53_traffic_policy" "my_traffic_policy" {
  name        = "my-traffic-policy"
  document    = jsonencode({
    Version = "2015-10-01"
    Statement = [
      {
        Action = "route53:CreateTrafficPolicyInstance"
        Effect = "Allow"
        Resource = "*"
        Condition = {}
      }
    ]
  })
  comment     = "Traffic policy for example.com"
}

resource "aws_route53_traffic_policy_instance" "my_policy_instance" {
  traffic_policy_id = aws_route53_traffic_policy.my_traffic_policy.id
  hosted_zone_id    = aws_route53_zone.my_zone.zone_id
  name              = "my-policy-instance"
}