resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

data "aws_iam_policy_document" "github_trust" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    # GitHub's immutable subject includes the numeric owner and repository IDs.
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:timrayrichards@16931231/timrayrichards.dev@1516059107:ref:refs/heads/main"]
    }
  }
}

resource "aws_iam_role" "homepage_deploy" {
  name               = "timrayrichards-homepage-deploy"
  assume_role_policy = data.aws_iam_policy_document.github_trust.json
}

data "aws_iam_policy_document" "homepage_upload" {
  statement {
    actions   = ["s3:PutObject"]
    resources = ["${aws_s3_bucket.homepage.arn}/*"]
  }
}

resource "aws_iam_role_policy" "homepage_upload" {
  name   = "upload-homepage"
  role   = aws_iam_role.homepage_deploy.id
  policy = data.aws_iam_policy_document.homepage_upload.json
}

output "homepage_deploy_role_arn" {
  description = "Role for the HOMEPAGE_DEPLOY_ROLE_ARN GitHub Actions variable."
  value       = aws_iam_role.homepage_deploy.arn
}
