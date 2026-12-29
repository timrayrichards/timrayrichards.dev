variable "budget_email" {
  description = "Email address for AWS budget alerts. Set in the local terraform.tfvars file."
  type        = string
  sensitive   = true
}

resource "aws_budgets_budget" "monthly" {
  name         = "monthly-project-cost"
  budget_type  = "COST"
  limit_amount = "5"
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

  # Track pre-tax costs before credits, like the project spend limit.
  cost_types {
    include_credit = false
    include_tax    = false
  }

  dynamic "notification" {
    for_each = [
      { type = "ACTUAL", threshold = 80 },
      { type = "ACTUAL", threshold = 100 },
      { type = "FORECASTED", threshold = 100 },
    ]

    content {
      notification_type          = notification.value.type
      comparison_operator        = "GREATER_THAN"
      threshold_type             = "PERCENTAGE"
      threshold                  = notification.value.threshold
      subscriber_email_addresses = [var.budget_email]
    }
  }
}
