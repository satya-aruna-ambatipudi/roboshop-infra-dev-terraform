resource "aws_instance" "db_component" {
  for_each               = var.db_components
  ami                    = local.ami_id
  instance_type          = var.instance_type
  subnet_id              = local.database_subnet_id
  vpc_security_group_ids = [local.component_sg_ids[each.key]]
  iam_instance_profile   = each.value == 1 ? aws_iam_instance_profile.db_profile[each.key].name : null
  # aws_iam_instance_profile.db_profile.name

  tags = merge(
    local.common_tags,
    {
      Name = "${var.project}-${var.environment}-${each.key}"
    }
  )
}

resource "terraform_data" "bootstrap" {
  for_each = var.db_components
  triggers_replace = [
    aws_instance.db_component[each.key].id,
  ]

  connection {
    type     = "ssh"
    user     = "ec2-user"
    password = "DevOps321"
    host     = aws_instance.db_component[each.key].private_ip
  }

  provisioner "file" {
    source      = "${path.module}/bootstrap.sh"
    destination = "/tmp/bootstrap.sh"

  }
  provisioner "remote-exec" {
    inline = [
      "chmod +x /tmp/bootstrap.sh",
      "sudo sh /tmp/bootstrap.sh ${each.key} ${var.environment}"
    ]
  }

}