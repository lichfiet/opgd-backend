resource "aws_lambda_function" "api" {
  function_name = "opgd-mail-manifest-api-${var.environment}"
  role          = aws_iam_role.lambda_role.arn
  handler       = "entrypoint.handler"
  runtime       = "python3.11"
  timeout       = 30
  memory_size   = 512

  # Hard ceiling on parallel runs, so a flood of requests can't run up the bill
  # or spam the inbox. Extra requests get throttled; the site retries with backoff.
  reserved_concurrent_executions = var.lambda_max_concurrency

  # Dummy zip for initial creation - deploy code using deploy.sh script
  filename         = "${path.module}/lambda_placeholder.zip"
  source_code_hash = filebase64sha256("${path.module}/lambda_placeholder.zip")

  environment {
    variables = {
      DYNAMODB_TABLE_NAME = aws_dynamodb_table.images_content.name
      S3_BUCKET_NAME      = aws_s3_bucket.images_content.bucket
      SES_SENDER_EMAIL    = var.ses_sender_email
      SES_RECIPIENT_EMAIL = var.ses_recipient_email
      ADMIN_API_KEY       = var.admin_api_key
      # Image URLs: the site's CloudFront (/images/* behavior) unless overridden
      CLOUDFRONT_DOMAIN    = var.cloudfront_domain != "" ? var.cloudfront_domain : var.site_domain
      RECAPTCHA_SECRET_KEY = var.recaptcha_secret_key
    }
  }
}

# CloudWatch Log Group
resource "aws_cloudwatch_log_group" "lambda_logs" {
  name              = "/aws/lambda/${aws_lambda_function.api.function_name}"
  retention_in_days = 7

  tags = {
    Name = "OPGD Lambda Logs"
  }
}
