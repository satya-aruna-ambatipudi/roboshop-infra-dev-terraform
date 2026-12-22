locals {
  ami_id             = data.aws_ami.joindevops.id
  private_subnet_id = split(",", data.aws_ssm_parameter.private_subnet_ids.value)[0]
  private_subnet_ids = split(",", data.aws_ssm_parameter.private_subnet_ids.value)
  component_sg_ids = {
    catalogue  = data.aws_ssm_parameter.catalogue_sg_id.value
    # redis    = data.aws_ssm_parameter.redis_sg_id.value
    # mysql    = data.aws_ssm_parameter.mysql_sg_id.value
    # rabbitmq = data.aws_ssm_parameter.rabbitmq_sg_id.value
  }
  account_id = data.aws_caller_identity.current.account_id
  backend_alb_listener_arn = data.aws_ssm_parameter.backend_alb_listener_arn.value
  zone_id = data.aws_route53_zone.hosted_zone.id
  vpc_id = data.aws_ssm_parameter.vpc_id.value
  domain_name = data.aws_route53_zone.hosted_zone.name
  common_name = "${ var.project }-${ var.environment }"
  common_tags = {
    Project     = "roboshop"
    Environment = "dev"
    Terraform   = true
  } 
}