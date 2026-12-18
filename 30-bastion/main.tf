resource "aws_instance" "bastion" {
  ami           = local.ami_id
  instance_type = var.instance_type
  subnet_id = local.public_subnet_id
  vpc_security_group_ids = [local.bastion_sg_id]
  iam_instance_profile = aws_iam_instance_profile.bastion.name

    # we are going to run terraform commads from this instance. So, this needs more disk
    root_block_device {
    volume_type           = "gp3"
    volume_size           = 50

    tags = local.common_tags

    }

    # destoys and recreates when user data changes
    user_data_replace_on_change = true

    # user data log will be created at /var/log/cloud_init_output.log
    user_data = templatefile("${path.module}/bastion.sh.tftpl", {
        partition_number = 4
        extra_disk_size = 20
  })
  tags = local.common_tags
}
