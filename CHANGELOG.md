# Changelog

All notable changes to this module are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
This file must be updated as part of every change to this module.

## [Unreleased]

## [1.0.0]

### Added

- Initial release: one `aws_ssm_document` per module instance, declared with a single `ssm_document = each.value`,
  with every argument and block of aws provider 6.70.0 (`document_type`, `document_format`, `version_name`,
  `target_type`, `permissions`, `attachments_source`, `region`, `tags`).
- `content` is a string used as is, or an object encoded with `jsonencode` (JSON, the default) or `yamlencode`
  (YAML); an object with `document_format = "TEXT"` is rejected.
- Name `<env>-<userDefinedString>` (no type suffix: the naming standard has none for an SSM document), case kept,
  overridable in `name`; sanitized to letters, digits and `_ . -`, cut at 128 characters; preconditions reject a name
  of fewer than 3 characters or starting with `aws`, `amazon` or `amzn`, a missing `document_type` and a missing `content`.
- `permissions.account_ids` may be a list of account IDs.
- Outputs `id`, `arn`, `name`, `document_version`, `latest_version`, `default_version` and `object`.
