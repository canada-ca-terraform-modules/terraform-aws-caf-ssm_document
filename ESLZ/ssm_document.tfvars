ssm_documents = {
  session-manager = {         # Key defines the userDefinedString; the name is "<env>-session-manager"
    document_type = "Session" # Required: Command, Automation, Session, Package, Policy, ApplicationConfiguration, ChangeCalendar, ...
    content = {               # Required: an object (encoded per document_format) or a string used as is
      schemaVersion = "1.0"
      description   = "Session Manager preferences"
      sessionType   = "Standard_Stream"
      inputs = {
        idleSessionTimeout = "20"
        runAsEnabled       = false
      }
    }
    # document_format = "JSON"        # Optional: JSON (default, an object content is jsonencode'd), YAML (yamlencode'd) or TEXT (string content only)

    # --- Naming ---
    # name = "SSM-SessionManagerRunShell" # Optional: overrides "<env>-<key>"; letters, digits, _ . - only, 3 to 128 characters,
    #                                     # not starting with aws, amazon or amzn (any case); the case is kept

    # --- The remaining aws_ssm_document arguments ---
    # version_name = "Release12.1"      # Optional: label of this version of the content (letters, digits, _ . -); unique across the document's versions
    # target_type  = "/AWS::EC2::Instance" # Optional: kind of resource the document runs on ("/" for all); without it the document runs on none
    # permissions = {                   # Optional: share the document; type is Share, account_ids is a list (or "all", or a comma-separated string)
    #   type        = "Share"
    #   account_ids = ["111122223333"]
    # }
    # attachments_source = [            # Optional (at most 20): files of an Automation or Package document
    #   {
    #     key    = "S3FileUrl"          # SourceUrl, S3FileUrl or AttachmentReference
    #     name   = "package.zip"        # Optional
    #     values = ["s3://bucket/package.zip"]
    #   }
    # ]
    # region = "ca-central-1"           # Optional: Default: the provider's region
    # tags = {                          # Optional: merged with ESLZ-level tags
    #   owner = "team-x"
    # }
  }
}
