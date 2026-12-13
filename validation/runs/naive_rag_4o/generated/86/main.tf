provider "aws" {
  region = "us-east-1"
}

resource "aws_route53_traffic_policy" "example" {
  name     = "example-traffic-policy"
  comment  = "Example Traffic Policy for Route 53"
  document = <<EOF
{
  "AWSPolicyFormatVersion": "2015-10-01",
  "RecordType": "A",
  "Endpoints": {
    "endpoint-primary": {
      "Type": "value",
      "Value": "192.0.2.1"
    },
    "endpoint-secondary": {
      "Type": "value",
      "Value": "192.0.2.2"
    }
  },
  "Rules": [
    {
      "RuleType": "Failover",
      "PrimaryEndpoint": "endpoint-primary",
      "SecondaryEndpoint": "endpoint-secondary"
    }
  ],
  "StartEndpoint": "endpoint-primary"
}
EOF
}