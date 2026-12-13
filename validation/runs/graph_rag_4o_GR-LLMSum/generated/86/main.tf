provider "aws" {
  region = "us-east-1"
}

resource "aws_route53_traffic_policy" "example" {
  name     = "example-traffic-policy"
  comment  = "This is a simple Route 53 traffic policy example."
  document = <<EOF
{
  "AWSPolicyFormatVersion": "2015-10-01",
  "RecordType": "A",
  "Endpoints": {
    "endpoint-start-1234": {
      "Type": "value",
      "Value": "192.0.2.44"
    }
  },
  "StartEndpoint": "endpoint-start-1234"
}
EOF
}