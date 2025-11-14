output "s3_bucket_id" {
  description = "The ID of the S3 bucket"
  value       = module.s3_bucket.bucket_id
}

output "s3_bucket_arn" {
  description = "The ARN of the S3 bucket"
  value       = module.s3_bucket.bucket_arn
}

output "lambda_function_name" {
  description = "Name of the Lambda function"
  value       = module.lambda_function.function_name
}

output "lambda_function_arn" {
  description = "ARN of the Lambda function"
  value       = module.lambda_function.function_arn
}

output "custom_resource_function_name" {
  description = "Name of the custom resource Lambda function"
  value       = module.custom_resource_lambda.function_name
}

output "custom_resource_function_arn" {
  description = "ARN of the custom resource Lambda function"
  value       = module.custom_resource_lambda.function_arn
}
