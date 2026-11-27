output "object" {
  description = "Returns the full aws_ssm_document resource object"
  value       = aws_ssm_document.this
  sensitive   = true
}

output "id" {
  description = "Returns the ID of the document (its name)"
  value       = aws_ssm_document.this.id
}

output "arn" {
  description = "Returns the ARN of the document"
  value       = aws_ssm_document.this.arn
}

output "name" {
  description = "Returns the name of the document"
  value       = aws_ssm_document.this.name
}

# --- resource-specific outputs below this line ---

output "document_version" {
  description = "Returns the current version of the document"
  value       = aws_ssm_document.this.document_version
}

output "latest_version" {
  description = "Returns the latest version of the document"
  value       = aws_ssm_document.this.latest_version
}

output "default_version" {
  description = "Returns the default version of the document"
  value       = aws_ssm_document.this.default_version
}
