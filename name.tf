## aws_ssm_document `name`: 3 to 128 characters of letters, digits and _ . - (pattern ^[a-zA-Z0-9_\-.]{3,128}$), not
## starting with a prefix AWS reserves (aws, amazon, amzn; AWSEC2, AWSConfigRemediation and AWSSupport start with
## "aws"). Names are case-sensitive, so the case of env and userDefinedString is kept. Letters, digits and "_.-" can
## stand anywhere, so the cut at 128 characters needs no trim; a name too short or reserved is rejected by a
## precondition in module.tf rather than silently altered.
## The auto-derived name is "<env>-<userDefinedString>" with no type suffix, because the suffix table of
## Documentation/Standards/AWS-Naming-and-Tagging-Suffixes.md has none for an SSM document. ssm_document.name
## overrides it (the case kept), run through the same sanitization.
locals {
  name-regex = "/[^0-9A-Za-z_.\\-]/"

  name-auto   = "${replace(var.env, local.name-regex, "")}-${replace(var.userDefinedString, local.name-regex, "")}"
  name-custom = try(var.ssm_document.name, null)

  document-name = substr(replace(local.name-custom != null ? local.name-custom : local.name-auto, local.name-regex, ""), 0, 128)

  name-reserved-prefix = [for p in ["aws", "amazon", "amzn"] : p if startswith(lower(local.document-name), p)]
}
