terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Environment = var.environment
      Project     = var.project_name
      ManagedBy   = "Terraform"
    }
  }
}

locals {
  common_tags = {
    Environment = var.environment
    Project     = var.project_name
  }
}

# S3 Module
module "s3_bucket" {
  source = "./modules/s3"

  bucket_name        = "${var.project_name}-${var.environment}-bucket"
  versioning_enabled = var.s3_versioning_enabled

  tags = local.common_tags
}

# Lambda Module
module "lambda_function" {
  source = "./modules/lambda"

  function_name      = "${var.project_name}-${var.environment}-function"
  lambda_source_file = var.lambda_source_path
  handler            = var.lambda_handler
  runtime            = var.lambda_runtime
  timeout            = var.lambda_timeout
  memory_size        = var.lambda_memory_size
  s3_bucket_arn      = module.s3_bucket.bucket_arn

  environment_variables = {
    ENVIRONMENT = var.environment
    BUCKET_NAME = module.s3_bucket.bucket_id
  }

  tags = local.common_tags
}

# Custom Resource Lambda Module
module "custom_resource_lambda" {
  source = "./modules/custom-resource-lambda"

  function_name = "${var.project_name}-${var.environment}-custom-resource"
  timeout       = 300

  environment_variables = {
    ENVIRONMENT = var.environment
  }

  custom_policy_statements = [
    {
      Effect = "Allow"
      Action = [
        "s3:GetObject",
        "s3:PutObject"
      ]
      Resource = "${module.s3_bucket.bucket_arn}/*"
    }
  ]

  resource_properties = {
    BucketName = module.s3_bucket.bucket_id
    Action     = "Initialize"
  }

  tags = local.common_tags
}
