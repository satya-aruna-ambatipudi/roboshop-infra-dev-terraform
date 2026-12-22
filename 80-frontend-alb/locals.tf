locals {
  public_subnet_ids = split(",", data.aws_ssm_parameter.public_subnet_ids.value)
  zone_id = data.aws_route53_zone.hosted_zone.id
  domain_name = data.aws_route53_zone.hosted_zone.name
  frontend_alb_sg_id = data.aws_ssm_parameter.frontend_alb_sg_id.value
  frontend_alb_certificate_arn = data.aws_ssm_parameter.frontend_alb_certificate_arn.value
  common_name = "${var.project}-${var.environment}"
  common_tags = {
    Project     = "roboshop"
    Environment = "dev"
    Terraform   = true
  }
  
}