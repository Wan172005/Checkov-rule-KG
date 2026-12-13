provider "aws" {
  region = "us-east-1"
}

# Create a Route 53 Hosted Zone
resource "aws_route53_zone" "primary" {
  name = "example.com"
}

# Create a Route 53 Traffic Policy
resource "aws_route53_traffic_policy" "example_policy" {
  name     = "example-policy"
  comment  = "Traffic policy for example.com"
  document = <<EOF
{
  "AWSPolicyFormatVersion": "2015-10-01",
  "RecordType": "A",
  "Endpoints": {
    "endpoint-start-NkPh": {
      "Type": "value",
      "Value": "10.0.0.2"
    }
  },
  "StartEndpoint": "endpoint-start-NkPh"
}
EOF
}

# Create a Route 53 Record to apply the Traffic Policy
resource "aws_route53_record" "www" {
  zone_id = aws_route53_zone.primary.zone_id
  name    = "www.example.com"
  type    = "A"
  ttl     = 300
  records = ["10.0.0.2"]
}