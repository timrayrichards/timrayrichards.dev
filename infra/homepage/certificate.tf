resource "aws_acm_certificate" "homepage" {
  # CloudFront requires viewer certificates in Northern Virginia.
  region            = "us-east-1"
  domain_name       = "timrayrichards.dev"
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

# Cloudflare hosts the validation record. Wait for ACM before updating CloudFront.
resource "aws_acm_certificate_validation" "homepage" {
  region          = aws_acm_certificate.homepage.region
  certificate_arn = aws_acm_certificate.homepage.arn
}

output "homepage_certificate_dns" {
  description = "DNS-only validation records to keep in Cloudflare for ACM renewal."
  value = {
    for option in aws_acm_certificate.homepage.domain_validation_options :
    option.domain_name => {
      type   = option.resource_record_type
      name   = option.resource_record_name
      target = option.resource_record_value
    }
  }
}
