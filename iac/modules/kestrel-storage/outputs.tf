output "bucket" {
  description = "Name of the bucket this module created."
  value       = aws_s3_bucket.this.bucket
}
