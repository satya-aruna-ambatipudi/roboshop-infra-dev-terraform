# 1. Create the IAM Role with an EC2 Trust Policy
resource "aws_iam_role" "bastion" {
  name = local.common_tags.Name

  # Terraform's "jsonencode" function converts a
  # Terraform expression result to valid JSON syntax.
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      },
    ]
  })

  tags = local.common_tags
}

# 2. Attach an IAM Policy to the Role
resource "aws_iam_role_policy_attachment" "bastion" {
  role       = aws_iam_role.bastion.name
  policy_arn = local.policy_arn
}

# 3. Create the Instance Profile (Acts as the container for the IAM Role)
resource "aws_iam_instance_profile" "bastion" {
  name = local.common_tags.name
  role = aws_iam_role.bastion.name
}
