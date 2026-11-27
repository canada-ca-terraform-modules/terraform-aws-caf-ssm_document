# terraform-aws-caf-ssm_document

CAF-compliant Terraform module for creating one SSM document (Systems Manager document) per module instance. Supports the `aws_ssm_document` resource of aws provider `~> 6.0` (tested against `6.70.0`).

## Usage

### ESLZ module block (`ESLZ/ssm_document.tf`)

```hcl
module "ssm_document" {
  source   = "github.com/canada-ca-terraform-modules/terraform-aws-caf-ssm_document.git?ref=v1.0.0"
  for_each = var.ssm_documents

  userDefinedString = each.key
  env               = var.env
  ssm_document      = each.value
  tags              = var.tags
}
```

Config is always a map keyed by name, so one stack can carry any number of documents. See [`ESLZ/ssm_document.tfvars`](ESLZ/ssm_document.tfvars) for the full set of `ssm_document` object parameters.

A blueprint can also call the module directly, for example the Session Manager preferences document, whose name AWS fixes (`SSM-SessionManagerRunShell`):

```hcl
module "session_manager_preferences" {
  source            = "../terraform-aws-caf-ssm_document"
  env               = "G3Pg"
  userDefinedString = "IRCC-W1-session-manager"
  tags              = local.tags

  ssm_document = {
    name            = "SSM-SessionManagerRunShell"
    document_type   = "Session"
    document_format = "JSON"
    content = {
      schemaVersion = "1.0"
      description   = "Session Manager preferences"
      sessionType   = "Standard_Stream"
      inputs        = { idleSessionTimeout = "20" }
    }
  }
}
```

`content` is an object (encoded with `jsonencode` for `JSON`, the default, or `yamlencode` for `YAML`) or a string used as is. `TEXT` documents take a string only.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.9 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | ~> 6.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | 6.70.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_ssm_document.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ssm_document) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_env"></a> [env](#input\_env) | (Required) env value used in name generation | `string` | n/a | yes |
| <a name="input_ssm_document"></a> [ssm\_document](#input\_ssm\_document) | (Required) Object describing the document (see TFVars Parameters in the README): `document_type` and `content` are required. Optional `name` key overrides the auto-derived "<env>-<userDefinedString>" name. | `any` | `{}` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags applied to all resources (merged with ssm\_document.tags) | `map(string)` | `{}` | no |
| <a name="input_userDefinedString"></a> [userDefinedString](#input\_userDefinedString) | (Required) UserDefinedString part of the name of the document | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_arn"></a> [arn](#output\_arn) | Returns the ARN of the document |
| <a name="output_default_version"></a> [default\_version](#output\_default\_version) | Returns the default version of the document |
| <a name="output_document_version"></a> [document\_version](#output\_document\_version) | Returns the current version of the document |
| <a name="output_id"></a> [id](#output\_id) | Returns the ID of the document (its name) |
| <a name="output_latest_version"></a> [latest\_version](#output\_latest\_version) | Returns the latest version of the document |
| <a name="output_name"></a> [name](#output\_name) | Returns the name of the document |
| <a name="output_object"></a> [object](#output\_object) | Returns the full aws\_ssm\_document resource object |
<!-- END_TF_DOCS -->

## TFVars Parameters

Every key of the `ssm_document` object. `document_type` and `content` are required.

| Parameter | Type | Default | Description |
| --------- | ---- | ------- | ----------- |
| `document_type` | string | n/a | Required. `Command`, `Automation`, `Session`, `Package`, `Policy`, `ApplicationConfiguration`, `ApplicationConfigurationSchema`, `ChangeCalendar`, `Automation.ChangeTemplate`, `CloudFormation`, `ConformancePackTemplate`, `QuickSetup`, ... (the provider validates the list). |
| `content` | string / object | n/a | Required. A string is used as is. An object is encoded with `jsonencode` when `document_format` is `JSON` (or unset) and with `yamlencode` when it is `YAML`; an object with `TEXT` is rejected. At most 64 KB. |
| `name` | string | `null` | Optional name used as the whole name. When omitted, defaults to `"<env>-<userDefinedString>"`. Either way the case is kept, characters other than letters, digits, `_ . -` are removed and the name is cut to 128 characters. A name must have at least 3 characters and must not start with `aws`, `amazon` or `amzn` (any case). |
| `document_format` | string | provider default (`JSON`) | `JSON`, `YAML` or `TEXT`. |
| `version_name` | string | `null` | Label of this version of the content (letters, digits, `_ . -`), unique across the document's versions and unchangeable. |
| `target_type` | string | `null` | Kind of resource the document runs on, for example `/AWS::EC2::Instance`; `/` for all. Without it the document runs on none. |
| `permissions` | map(string) | `null` | Shares the document: `type` is `Share`, `account_ids` is a list of account IDs (joined with commas by the module), `all`, or a comma-separated string. |
| `attachments_source` | list(object) | `[]` | At most 20 entries `{ key, name, values }` describing the files of an `Automation` or `Package` document; `key` is `SourceUrl`, `S3FileUrl` or `AttachmentReference`, `name` is optional, `values` is a list of strings. |
| `region` | string | provider region | Region of the document. |
| `tags` | map(string) | `{}` | Merged with ESLZ-level tags. |

## Naming

The name is `<env>-<userDefinedString>`, case kept (SSM document names are case-sensitive), for example `G3Pg-IRCC-W1-session-manager`. It has no type suffix: the suffix table of [`AWS-Naming-and-Tagging-Suffixes.md`](../../../Documentation/Standards/AWS-Naming-and-Tagging-Suffixes.md) has none for an SSM document. `ssm_document.name` replaces it, for a document whose name AWS or a consumer fixes.

AWS restricts a document name to 3 to 128 characters of letters, digits, `_`, `.` and `-`, not starting with `aws`, `amazon` or `amzn` (the reserved list also names `AWSEC2`, `AWSConfigRemediation` and `AWSSupport`, which start with `aws`; the module rejects the prefix in any case, a stricter reading than AWS's documentation states). The module removes other characters and cuts at 128; letters, digits, `_`, `.` and `-` are valid anywhere, so the cut needs no trim. A name that ends up shorter than 3 characters or with a reserved prefix is rejected by a precondition naming the value, not altered.

## Scope

The module covers `aws_ssm_document`, the only resource with that prefix. `scripts/coverage_check.sh hashicorp/aws 6.70.0 aws_ssm_document .` reports full parity.

Not part of this module:

- Other `aws_ssm_*` resources: parameters (`aws_ssm_parameter`, already `terraform-aws-caf-ssm_parameter`), associations, maintenance windows, patch baselines, default patch baselines, resource data syncs, service settings and activations are other families with their own lifecycle.
- The `Requires` field of the CreateDocument API (AWS AppConfig only) is not an argument of provider 6.70.0, so the module cannot set it.
- The `id` argument of the resource (optional, computed) and the computed attributes `tags_all`, `status`, `hash`, `owner`, `parameter` and others are not inputs; the resource object is in the `object` output, and `arn`, `id`, `name`, `document_version`, `latest_version` and `default_version` have their own outputs.
