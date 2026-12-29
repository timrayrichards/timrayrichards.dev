resource "aws_s3_bucket" "homepage" {
  bucket_prefix = "timrayrichards-homepage-"
}

resource "aws_s3_bucket_public_access_block" "homepage" {
  bucket = aws_s3_bucket.homepage.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "homepage" {
  bucket = aws_s3_bucket.homepage.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "homepage" {
  bucket = aws_s3_bucket.homepage.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

output "homepage_bucket_name" {
  description = "S3 bucket for the built homepage assets."
  value       = aws_s3_bucket.homepage.id
}
