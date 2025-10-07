# © 2024 Amazon Web Services, Inc. or its affiliates. All Rights Reserved.
# This AWS Content is provided subject to the terms of the AWS Customer Agreement available at
# http://aws.amazon.com/agreement or other written agreement between Customer and either
# Amazon Web Services, Inc. or Amazon Web Services EMEA SARL or both.

locals {
  region1 = "us-east-1"
  region2 = "us-east-2"

  ct_management_account_id = [
    for account in data.aws_organizations_organization.current.accounts : account.id
    if account.name == "CT-Management"
  ][0]
}

data "aws_caller_identity" "current" {}

data "aws_organizations_organization" "current" {
  provider = aws.ct-management
}
