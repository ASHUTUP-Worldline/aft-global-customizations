# © 2024 Amazon Web Services, Inc. or its affiliates. All Rights Reserved.
# This AWS Content is provided subject to the terms of the AWS Customer Agreement available at
# http://aws.amazon.com/agreement or other written agreement between Customer and either
# Amazon Web Services, Inc. or Amazon Web Services EMEA SARL or both.

data "aws_caller_identity" "current" {}
data "aws_organizations_organization" "current" {}

resource "aws_ssm_parameter" "this" {
  name        = "/aft/kms/account_kms_cmk"
  type        = "SecureString"
  description = "Account level KMS Key"
  key_id      = aws_kms_key.this.arn
  value       = aws_kms_key.this.arn

  depends_on = [aws_kms_key_policy.this]
}

resource "aws_kms_key" "this" {
  description              = "Account level KMS Key"
  key_usage                = "ENCRYPT_DECRYPT"
  customer_master_key_spec = "SYMMETRIC_DEFAULT"
  deletion_window_in_days  = 30
  enable_key_rotation      = true
  multi_region             = false
}

resource "aws_kms_alias" "this" {
  name          = "alias/aft/account_kms_cmk"
  target_key_id = aws_kms_key.this.key_id
}

resource "aws_kms_key_policy" "this" {
  key_id = aws_kms_key.this.id

  policy = jsonencode({
    Id      = "account_kms_cmk"
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "Allow Key Administrators"
        Effect = "Allow"
        Action = [
          "kms:CancelKeyDeletion",
          "kms:CreateAlias",
          "kms:CreateGrant",
          "kms:CreateKey",
          "kms:Decrypt",
          "kms:DeleteAlias",
          "kms:DescribeKey",
          "kms:DisableKey",
          "kms:DisableKeyRotation",
          "kms:EnableKey",
          "kms:EnableKeyRotation",
          "kms:Encrypt",
          "kms:GenerateDataKey",
          "kms:Get*",
          "kms:List*",
          "kms:PutKeyPolicy",
          "kms:ReEncryptFrom",
          "kms:ReEncryptTo",
          "kms:ReplicateKey",
          "kms:RevokeGrant",
          "kms:ScheduleKeyDeletion",
          "kms:TagResource",
          "kms:UntagResource",
          "kms:UpdateAlias",
          "kms:UpdateKeyDescription"
        ]
        Principal = {
          AWS = [
            "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/AWSAFTExecution",
            "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
          ]
        }
        Resource = aws_kms_key.this.arn
      },
      {
        Sid    = "Allow current account wide access"
        Effect = "Allow"
        Action = [
          "kms:Get*",
          "kms:List*",
          "kms:DescribeKey",
          "kms:Decrypt",
          "kms:Encrypt",
          "kms:GenerateDataKey",
          "kms:ReEncryptFrom",
          "kms:ReEncryptTo",
        ]
        Principal = "*"
        Resource  = aws_kms_key.this.arn

        Condition = {
          "StringEquals" = {
            "kms:CallerAccount" : data.aws_caller_identity.current.account_id
          }
        }
      }
    ]
  })
}
