# 1. Create the IAM Role with a Trust Policy allowing EC2 to assume it
resource "aws_iam_role" "db_role" {

  for_each = {
    for k, v in var.db_components : k => v
    if v == 1
  }

  name = "${var.project}-${var.environment}-${each.key}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "https://ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = merge(
    local.common_tags,
    {
      Nmae = "${var.project}-${var.environment}-${each.key}"
    }
  )
}

# 2. Create the Custom IAM Policy (Permissions Policy)
resource "aws_iam_policy" "db_policy" {

  for_each = {
    for k, v in var.db_components : k => v
    if v == 1
  }

  name        = "${var.project}-${var.environment}-${each.key}"
  description = "Custom policy granting read access to a specific SSM parameters for db instances"

  policy = templatefile("${path.module}/${each.key}-policy.json.tftpl", {
    account_id  = local.account_id
    project     = var.project
    environment = var.environment
    region      = var.region
  })

  tags = merge(
    local.common_tags,
    {
      Nmae = "${var.project}-${var.environment}-${each.key}"
    }
  )
}

# 3. Attach the Custom Policy to the IAM Role
resource "aws_iam_role_policy_attachment" "attach_policy" {
  for_each = {
    for k, v in var.db_components : k => v
    if v == 1
  }
  role       = aws_iam_role.db_role[each.key].name
  policy_arn = aws_iam_policy.db_policy[each.key].arn
}

# 4. Create the Instance Profile and link the IAM Role
resource "aws_iam_instance_profile" "db_profile" {

  for_each = {
    for k, v in var.db_components : k => v
    if v == 1
  }
  name = "${var.project}-${var.environment}-${each.key}"
  role = aws_iam_role.db_role[each.key].name
}
