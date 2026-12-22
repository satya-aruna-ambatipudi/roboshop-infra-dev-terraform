locals {
  private_subnet_ids = split(",", data.aws_ssm_parameter.private_subnet_ids.value)
  zone_id = data.aws_route53_zone.hosted_zone.id
  domain_name = data.aws_route53_zone.hosted_zone.name
  backend_alb_sg_id = data.aws_ssm_parameter.backend_alb_sg_id.value
  common_name = "${var.project}-${var.environment}"
  common_tags = {
    Project     = "roboshop"
    Environment = "dev"
    Terraform   = true
  }
  
}