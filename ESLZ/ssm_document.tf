terraform {
  required_version = ">= 1.9"
}

variable "ssm_documents" {
  description = "SSM documents to deploy, keyed by name"
  type        = any
  default     = {}
}

module "ssm_document" {
  source   = "github.com/canada-ca-terraform-modules/terraform-aws-caf-ssm_document.git?ref=v1.0.0"
  for_each = var.ssm_documents

  userDefinedString = each.key
  env               = var.env
  ssm_document      = each.value
  tags              = var.tags
}
