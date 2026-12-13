provider "aws" {
  region = "us-east-1"
}

# Create a Route53 Traffic Policy
resource "aws_route53_traffic_policy" "example_policy" {
  name     = "example-traffic-policy"
  comment  = "Traffic policy for routing DNS queries"
  document = <<EOF
{
  "AWSPolicyFormatVersion": "2015-10-01",
  "RecordType": "A",
  "Endpoints": {
    "endpoint-start-NkPh": {
      "Type": "value",
      "Value": "192.0.2.1"
    }
  },
  "StartEndpoint": "endpoint-start-NkPh"
}
EOF
}

# Create a Route53 Hosted Zone
resource "aws_route53_zone" "example_zone" {
  name = "example.com"
}

# Create a Route53 Record using the Traffic Policy
resource "aws_route53_record" "example_record" {
  zone_id = aws_route53_zone.example_zone.zone_id
  name    = "www.example.com"
  type    = "A"
  ttl     = 300
  records = ["192.0.2.1"]
}