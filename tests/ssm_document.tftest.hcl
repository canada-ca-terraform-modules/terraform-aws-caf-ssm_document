# One run per feature, proving both presence (when configured) and absence (when not), plus the naming edge cases:
# a name of 3 to 128 characters of letters, digits and _ . -, not starting with aws, amazon or amzn. Brute force over
# the derivation showed only two ways to break it: fewer than 3 characters and a reserved prefix; the cut at 128
# characters never breaks a rule (no begin/end constraint).

mock_provider "aws" {}

variables {
  env               = "G3Pg"
  userDefinedString = "IRCC-W1-session-manager"
  tags              = { environment = "test" }
  ssm_document = {
    document_type = "Session"
    content = {
      schemaVersion = "1.0"
      description   = "Session Manager preferences"
      sessionType   = "Standard_Stream"
      inputs = {
        idleSessionTimeout  = "20"
        runAsEnabled        = false
        s3EncryptionEnabled = true
      }
    }
  }
}

# ---------------------------------------------------------------------------
# core resource, content and defaults
# ---------------------------------------------------------------------------
run "default_is_a_json_document_named_env_key" {
  command = plan

  assert {
    condition     = aws_ssm_document.this.name == "G3Pg-IRCC-W1-session-manager" && aws_ssm_document.this.document_type == "Session"
    error_message = "The name must be <env>-<userDefinedString>, case kept, and document_type passed through"
  }
  assert {
    condition     = aws_ssm_document.this.content == jsonencode(var.ssm_document.content) && jsondecode(aws_ssm_document.this.content).sessionType == "Standard_Stream"
    error_message = "An object content must be jsonencoded by default"
  }
  assert {
    condition     = aws_ssm_document.this.document_format == null && aws_ssm_document.this.version_name == null && aws_ssm_document.this.target_type == null && aws_ssm_document.this.permissions == null
    error_message = "document_format, version_name, target_type and permissions must stay unset unless configured"
  }
  assert {
    condition     = length(aws_ssm_document.this.attachments_source) == 0
    error_message = "attachments_source must be empty by default"
  }
  assert {
    condition     = aws_ssm_document.this.tags["environment"] == "test" && aws_ssm_document.this.tags["module"] == "terraform-aws-caf-ssm_document"
    error_message = "ESLZ tags and the module tag must be applied"
  }
}

run "yaml_format_yamlencodes_an_object" {
  command = plan

  variables {
    ssm_document = {
      document_type   = "Command"
      document_format = "YAML"
      content = {
        schemaVersion = "2.2"
        mainSteps     = [{ action = "aws:runShellScript", name = "hello", inputs = { runCommand = ["echo hello"] } }]
      }
    }
  }

  assert {
    condition     = aws_ssm_document.this.document_format == "YAML" && aws_ssm_document.this.content == yamlencode(var.ssm_document.content)
    error_message = "An object content must be yamlencoded for YAML"
  }
  assert {
    condition     = yamldecode(aws_ssm_document.this.content).mainSteps[0].action == "aws:runShellScript"
    error_message = "The YAML content must decode to the object"
  }
}

run "a_string_content_is_used_as_is" {
  command = plan

  variables {
    ssm_document = {
      document_type   = "Command"
      document_format = "TEXT"
      content         = "plain text document"
    }
  }

  assert {
    condition     = aws_ssm_document.this.content == "plain text document" && aws_ssm_document.this.document_format == "TEXT"
    error_message = "A string content must be passed through unchanged"
  }
}

run "a_json_string_is_not_encoded_again" {
  command = plan

  variables {
    ssm_document = {
      document_type = "Session"
      content       = "{\"schemaVersion\":\"1.0\"}"
    }
  }

  assert {
    condition     = aws_ssm_document.this.content == "{\"schemaVersion\":\"1.0\"}"
    error_message = "A string content must not be encoded again"
  }
}

run "an_object_content_with_text_format_fails" {
  command = plan

  variables {
    ssm_document = {
      document_type   = "Command"
      document_format = "TEXT"
      content         = { a = "b" }
    }
  }

  expect_failures = [aws_ssm_document.this]
}

run "a_missing_content_fails" {
  command = plan

  variables {
    ssm_document = { document_type = "Session" }
  }

  expect_failures = [aws_ssm_document.this]
}

run "a_missing_document_type_fails" {
  command = plan

  variables {
    ssm_document = { content = "{}" }
  }

  expect_failures = [aws_ssm_document.this]
}

# ---------------------------------------------------------------------------
# optional arguments and blocks
# ---------------------------------------------------------------------------
run "version_name_and_target_type_are_passed_through" {
  command = plan

  variables {
    ssm_document = {
      document_type = "Command"
      content       = { schemaVersion = "2.2" }
      version_name  = "Release12.1"
      target_type   = "/AWS::EC2::Instance"
      region        = "ca-central-1"
    }
  }

  assert {
    condition     = aws_ssm_document.this.version_name == "Release12.1" && aws_ssm_document.this.target_type == "/AWS::EC2::Instance" && aws_ssm_document.this.region == "ca-central-1"
    error_message = "version_name, target_type and region must be passed through"
  }
}

run "permissions_join_a_list_of_account_ids" {
  command = plan

  variables {
    ssm_document = {
      document_type = "Command"
      content       = { schemaVersion = "2.2" }
      permissions   = { type = "Share", account_ids = ["111122223333", "444455556666"] }
    }
  }

  assert {
    condition     = aws_ssm_document.this.permissions["type"] == "Share" && aws_ssm_document.this.permissions["account_ids"] == "111122223333,444455556666"
    error_message = "A list of account IDs must be joined with commas"
  }
}

run "permissions_keep_a_string_of_account_ids" {
  command = plan

  variables {
    ssm_document = {
      document_type = "Command"
      content       = { schemaVersion = "2.2" }
      permissions   = { type = "Share", account_ids = "all" }
    }
  }

  assert {
    condition     = aws_ssm_document.this.permissions["account_ids"] == "all"
    error_message = "A string of account IDs must be passed as is"
  }
}

run "attachments_source_blocks_are_created" {
  command = plan

  variables {
    ssm_document = {
      document_type = "Automation"
      content       = { schemaVersion = "0.3", mainSteps = [] }
      attachments_source = [
        { key = "S3FileUrl", name = "package.zip", values = ["s3://bucket/package.zip"] },
        { key = "SourceUrl", values = ["https://example.com/files"] },
      ]
    }
  }

  assert {
    condition     = length(aws_ssm_document.this.attachments_source) == 2
    error_message = "One attachments_source block per entry"
  }
  assert {
    condition     = one([for a in aws_ssm_document.this.attachments_source : a if a.key == "S3FileUrl"]).name == "package.zip" && one([for a in aws_ssm_document.this.attachments_source : a if a.key == "SourceUrl"]).name == null
    error_message = "name must be passed through when set and stay unset otherwise"
  }
}

run "tags_are_merged" {
  command = plan

  variables {
    ssm_document = {
      document_type = "Session"
      content       = { schemaVersion = "1.0" }
      tags          = { owner = "team-x" }
    }
  }

  assert {
    condition     = aws_ssm_document.this.tags["owner"] == "team-x" && aws_ssm_document.this.tags["environment"] == "test"
    error_message = "Object tags and ESLZ tags must be merged"
  }
}

# ---------------------------------------------------------------------------
# naming edge cases
# ---------------------------------------------------------------------------
run "naming_custom_name_override" {
  command = plan

  variables {
    ssm_document = {
      name          = "SSM-SessionManagerRunShell"
      document_type = "Session"
      content       = { schemaVersion = "1.0" }
    }
  }

  assert {
    condition     = aws_ssm_document.this.name == "SSM-SessionManagerRunShell"
    error_message = "ssm_document.name must override the auto-derived name with the case kept"
  }
}

run "naming_custom_name_is_sanitized" {
  command = plan

  variables {
    ssm_document = {
      name          = "My Custom/Name!_v1.0"
      document_type = "Session"
      content       = { schemaVersion = "1.0" }
    }
  }

  assert {
    condition     = aws_ssm_document.this.name == "MyCustomName_v1.0"
    error_message = "Characters other than letters, digits and _ . - must be removed from a custom name, the case kept"
  }
}

run "naming_auto_name_is_sanitized" {
  command = plan

  variables {
    env               = "G3 Pg!"
    userDefinedString = "My App/x"
  }

  assert {
    condition     = aws_ssm_document.this.name == "G3Pg-MyAppx"
    error_message = "Disallowed characters must be removed from env and userDefinedString, the case kept"
  }
}

run "naming_minimum_length_is_accepted" {
  command = plan

  variables {
    ssm_document = {
      name          = "abc"
      document_type = "Session"
      content       = { schemaVersion = "1.0" }
    }
  }

  assert {
    condition     = aws_ssm_document.this.name == "abc"
    error_message = "A 3-character name is the minimum and must be accepted"
  }
}

run "naming_too_short_fails" {
  command = plan

  variables {
    ssm_document = {
      name          = "ab"
      document_type = "Session"
      content       = { schemaVersion = "1.0" }
    }
  }

  expect_failures = [aws_ssm_document.this]
}

run "naming_empty_after_sanitization_fails" {
  command = plan

  variables {
    env               = "!!"
    userDefinedString = "??"
  }

  expect_failures = [aws_ssm_document.this]
}

run "naming_empty_key_fails" {
  command = plan

  variables {
    env               = "G"
    userDefinedString = ""
  }

  expect_failures = [aws_ssm_document.this]
}

run "naming_maximum_length_is_accepted" {
  command = plan

  variables {
    env               = "G3Pg"
    userDefinedString = join("", [for i in range(123) : "x"])
  }

  assert {
    condition     = length(aws_ssm_document.this.name) == 128
    error_message = "A name of exactly 128 characters must be kept whole"
  }
}

run "naming_truncation_boundary" {
  command = plan

  variables {
    env               = "G3Pg"
    userDefinedString = join("", [for i in range(130) : "x"])
  }

  assert {
    condition     = length(aws_ssm_document.this.name) == 128 && startswith(aws_ssm_document.this.name, "G3Pg-x") && can(regex("^[a-zA-Z0-9_\\-.]{3,128}$", aws_ssm_document.this.name))
    error_message = "A longer name must be cut at 128 characters and stay within the allowed pattern"
  }
}

run "naming_cut_may_end_on_a_separator" {
  command = plan

  variables {
    env               = "G3Pg"
    userDefinedString = "${join("", [for i in range(122) : "x"])}-yy"
  }

  assert {
    condition     = length(aws_ssm_document.this.name) == 128 && endswith(aws_ssm_document.this.name, "x-")
    error_message = "A hyphen is valid anywhere in a name, so the cut needs no trim"
  }
}

run "naming_leading_separators_are_valid" {
  command = plan

  variables {
    env               = "-"
    userDefinedString = "."
  }

  assert {
    condition     = aws_ssm_document.this.name == "--."
    error_message = "A name may begin with a hyphen or a dot"
  }
}

run "naming_reserved_prefix_aws_fails" {
  command = plan

  variables {
    ssm_document = {
      name          = "AWS-RunShellScript"
      document_type = "Command"
      content       = { schemaVersion = "2.2" }
    }
  }

  expect_failures = [aws_ssm_document.this]
}

run "naming_reserved_prefix_awssupport_fails" {
  command = plan

  variables {
    ssm_document = {
      name          = "AWSSupport-Thing"
      document_type = "Automation"
      content       = { schemaVersion = "0.3" }
    }
  }

  expect_failures = [aws_ssm_document.this]
}

run "naming_reserved_prefix_amazon_fails" {
  command = plan

  variables {
    ssm_document = {
      name          = "amazon-thing"
      document_type = "Command"
      content       = { schemaVersion = "2.2" }
    }
  }

  expect_failures = [aws_ssm_document.this]
}

run "naming_reserved_prefix_amzn_fails" {
  command = plan

  variables {
    ssm_document = {
      name          = "Amzn.thing"
      document_type = "Command"
      content       = { schemaVersion = "2.2" }
    }
  }

  expect_failures = [aws_ssm_document.this]
}

run "naming_reserved_prefix_from_env_fails" {
  command = plan

  variables {
    env               = "aws"
    userDefinedString = "x"
  }

  expect_failures = [aws_ssm_document.this]
}

run "naming_reserved_word_inside_a_name_is_accepted" {
  command = plan

  variables {
    ssm_document = {
      name          = "G3Pg-aws-amazon"
      document_type = "Session"
      content       = { schemaVersion = "1.0" }
    }
  }

  assert {
    condition     = aws_ssm_document.this.name == "G3Pg-aws-amazon"
    error_message = "Only a prefix is reserved"
  }
}
