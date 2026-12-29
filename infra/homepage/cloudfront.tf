data "aws_cloudfront_cache_policy" "static" {
  name = "Managed-CachingOptimized"
}

data "aws_cloudfront_response_headers_policy" "security" {
  name = "Managed-SecurityHeadersPolicy"
}

resource "aws_cloudfront_origin_access_control" "homepage" {
  name                              = aws_s3_bucket.homepage.id
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_distribution" "homepage" {
  aliases             = [aws_acm_certificate.homepage.domain_name]
  enabled             = true
  is_ipv6_enabled     = true
  http_version        = "http2and3"
  default_root_object = "index.html"
  comment             = "timrayrichards.dev homepage"

  origin {
    domain_name              = aws_s3_bucket.homepage.bucket_regional_domain_name
    origin_id                = aws_s3_bucket.homepage.id
    origin_access_control_id = aws_cloudfront_origin_access_control.homepage.id
  }

  default_cache_behavior {
    target_origin_id           = aws_s3_bucket.homepage.id
    viewer_protocol_policy     = "redirect-to-https"
    allowed_methods            = ["GET", "HEAD"]
    cached_methods             = ["GET", "HEAD"]
    compress                   = true
    cache_policy_id            = data.aws_cloudfront_cache_policy.static.id
    response_headers_policy_id = data.aws_cloudfront_response_headers_policy.security.id
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    acm_certificate_arn      = aws_acm_certificate_validation.homepage.certificate_arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2025"
  }
}

data "aws_iam_policy_document" "homepage" {
  statement {
    sid       = "AllowCloudFrontRead"
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.homepage.arn}/*"]

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [aws_cloudfront_distribution.homepage.arn]
    }
  }
}

resource "aws_s3_bucket_policy" "homepage" {
  bucket = aws_s3_bucket.homepage.id
  policy = data.aws_iam_policy_document.homepage.json
}

output "homepage_url" {
  value = "https://${aws_cloudfront_distribution.homepage.domain_name}"
}
