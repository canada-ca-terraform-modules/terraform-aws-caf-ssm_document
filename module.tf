## One SSM document per module instance. `content` is a string used as is, or an object encoded per
## document_format: jsonencode for JSON (the provider default), yamlencode for YAML. TEXT documents are strings only.
locals {
  document-format = upper(try(var.ssm_document.document_format, "JSON"))
  content-raw     = try(var.ssm_document.content, null)
  content-is-text = try(tostring(local.content-raw), null) != null
  content = (
    local.content-raw == null ? null :
    local.content-is-text ? tostring(local.content-raw) :
    local.document-format == "YAML" ? yamlencode(local.content-raw) :
    jsonencode(local.content-raw)
  )

  # A list of account IDs is joined; "all" or a comma-separated string passes as is.
  permissions = try(var.ssm_document.permissions, null) == null ? null : {
    for k, v in var.ssm_document.permissions : k => try(join(",", v), v)
  }
}

resource "aws_ssm_document" "this" {
  name            = local.document-name
  document_type   = try(var.ssm_document.document_type, null)
  content         = local.content
  document_format = try(var.ssm_document.document_format, null)
  version_name    = try(var.ssm_document.version_name, null)
  target_type     = try(var.ssm_document.target_type, null)
  permissions     = local.permissions
  region          = try(var.ssm_document.region, null)

  dynamic "attachments_source" {
    for_each = try(var.ssm_document.attachments_source, [])

    content {
      key    = attachments_source.value.key
      name   = try(attachments_source.value.name, null)
      values = attachments_source.value.values
    }
  }

  # Tags - Merging tags provided by ESLZ with tags provided by the user.
  tags = merge(var.tags, try(var.ssm_document.tags, {}), local.module_tag)

  lifecycle {
    precondition {
      condition     = length(local.document-name) >= 3
      error_message = "The document name \"${local.document-name}\" has fewer than 3 characters: a name has 3 to 128 characters of letters, digits and _ . - (check env, userDefinedString or ssm_document.name)."
    }
    precondition {
      condition     = length(local.name-reserved-prefix) == 0
      error_message = "The document name \"${local.document-name}\" starts with \"${try(local.name-reserved-prefix[0], "")}\" (any case); AWS reserves the prefixes aws, amazon and amzn for its own documents."
    }
    precondition {
      condition     = try(var.ssm_document.document_type, null) != null
      error_message = "ssm_document.document_type is required (Command, Automation, Session, Package, Policy, ...)."
    }
    precondition {
      condition     = local.content != null
      error_message = "ssm_document.content is required: a string, or an object encoded per document_format."
    }
    precondition {
      condition     = local.content-is-text || local.document-format != "TEXT"
      error_message = "Document ${local.document-name}: ssm_document.content must be a string when document_format is TEXT; only JSON and YAML encode an object."
    }
  }
}
