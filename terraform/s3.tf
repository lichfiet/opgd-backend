resource "aws_s3_bucket" "images_content" {
  bucket = "opgd-images-content-${var.environment}"

  tags = {
    Name = "OPGD Images Content"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "images_content" {
  bucket = aws_s3_bucket.images_content.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "images_content" {
  bucket = aws_s3_bucket.images_content.id

  # Images are only served through CloudFront (site /images/*), never straight from S3.
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true

  # Drop the public statement from the bucket policy before blocking public policies.
  depends_on = [aws_s3_bucket_policy.images_content]
}

# CloudFront Origin Access Identity
resource "aws_cloudfront_origin_access_identity" "s3_oai" {
  comment = "OAI for OPGD S3 bucket"
}

# S3 Bucket Policy: CloudFront only (legacy OAI distribution + site OAC)
resource "aws_s3_bucket_policy" "images_content" {
  bucket = aws_s3_bucket.images_content.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowCloudFrontOAI"
        Effect = "Allow"
        Principal = {
          AWS = aws_cloudfront_origin_access_identity.s3_oai.iam_arn
        }
        Action   = "s3:GetObject"
        Resource = "${aws_s3_bucket.images_content.arn}/*"
      },
      {
        Sid    = "AllowSiteCloudFrontOAC"
        Effect = "Allow"
        Principal = {
          Service = "cloudfront.amazonaws.com"
        }
        Action   = "s3:GetObject"
        Resource = "${aws_s3_bucket.images_content.arn}/*"
        Condition = {
          StringEquals = {
            "AWS:SourceArn" = aws_cloudfront_distribution.site.arn
          }
        }
      }
    ]
  })
}
