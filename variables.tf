variable "tags" {
  description = "Tags applied to all resources (merged with ssm_document.tags)"
  type        = map(string)
  default     = {}
}

variable "env" {
  description = "(Required) env value used in name generation"
  type        = string
}

variable "userDefinedString" {
  description = "(Required) UserDefinedString part of the name of the document"
  type        = string
}

variable "ssm_document" {
  description = "(Required) Object describing the document (see TFVars Parameters in the README): `document_type` and `content` are required. Optional `name` key overrides the auto-derived \"<env>-<userDefinedString>\" name."
  type        = any
  default     = {}
}
