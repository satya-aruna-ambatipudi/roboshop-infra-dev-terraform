resource "aws_instance" "openvpn" {
  ami           = "ami-056fe8a449e02bdb8"
  instance_type = "t3.small"
  subnet_id = local.public_subnet_id
  vpc_security_group_ids = [local.vpn_sg_id]
  user_data = file("vpn.sh")

  tags = merge(
    {
        Name = "${var.project}-${var.environment}-openvpn"
    },
    local.common_tags
  )
}