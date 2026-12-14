variable "aws_region" {
  description = "AWS region for deployment"
  type        = string
  default     = "us-west-1"
}

variable "environment" {
  description = "Environment name (e.g., dev, staging, prod)"
  type        = string
  default     = "prod"
}

variable "admin_api_key" {
  description = "Admin API key for authenticated endpoints"
  type        = string
  sensitive   = true
}

variable "cloudfront_domain" {
  description = "CloudFront distribution domain (optional, for image URLs)"
  type        = string
  default     = ""
}

variable "ses_sender_email" {
  description = "SES sender email address"
  type        = string
  default     = "noreply@onpointgaragedoors.com"
}

variable "ses_recipient_email" {
  description = "Business email to receive contact submissions"
  type        = string
  default     = "info@onpointgaragedoors.com"
}

variable "recaptcha_secret_key" {
  description = "reCAPTCHA v3 secret key for contact form (leave empty to disable)"
  type        = string
  default     = ""
  sensitive   = true
}

variable "lambda_max_concurrency" {
  description = "Reserved concurrency for the API Lambda (hard cap on parallel runs)"
  type        = number
  default     = 4
}

variable "api_rate_limit" {
  description = "API Gateway steady-state requests per second for the whole stage"
  type        = number
  default     = 10
}

variable "api_burst_limit" {
  description = "API Gateway burst size for the whole stage"
  type        = number
  default     = 20
}

variable "budget_alert_email" {
  description = "Where the API cost alert goes. Empty = no budget."
  type        = string
  default     = ""
}

variable "budget_monthly_usd" {
  description = "Monthly spend on Lambda + API Gateway + CloudFront that triggers an alert"
  type        = number
  default     = 5
}
