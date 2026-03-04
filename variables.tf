variable "aws_account_id" {
  description = "Target AWS Account ID"
  type        = string
  default     = "053414412653"
}

variable "name" {
  description = "Name prefix for resources"
  type        = string
  default     = "tf-tasky-vulnerable"
}

variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "mongo_username" {
  description = "MongoDB admin username"
  type        = string
  sensitive   = true
  default     = "admin"
}

variable "mongo_password" {
  description = "MongoDB admin password"
  type        = string
  sensitive   = true
}

variable "environment" {
  description = "Environment tag"
  type        = string
  default     = "VULNERABLE-FOR-TESTING-ONLY"
}
