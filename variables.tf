variable "environment" {
  type        = string
  description = "Deployment environment. Must be either 'dev' or 'prod'."

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "environment must be either 'dev' or 'prod'."
  }
}

variable "project_name" {
  type        = string
  description = "Name of the project. Used as a prefix when composing the S3 bucket name."
}

variable "region" {
  type        = string
  description = "AWS region where the resources will be deployed."
  default     = "us-east-1"
}

variable "bucket_suffix" {
  type        = string
  description = "Suffix that describes the purpose of the bucket (e.g. 'uploads', 'assets')."
}
