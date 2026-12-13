provider "aws" {
  region = "us-east-1"
}

# Create a Route 53 hosted zone
resource "aws_route53_zone" "example" {
  name = "example"
}

# Create a TXT record for domain ownership verification
resource "aws_route53_record" "ownership_verification" {
  name    = "_ownership.example"
  type    = "TXT"
  zone_id = aws_route53_zone.example.zone_id
  ttl     = 300

  records = ["passwordpassword"]
}