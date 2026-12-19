locals {
  ami_id             = data.aws_ami.joindevops.id
  database_subnet_id = split(",", data.aws_ssm_parameter.database_subnet_ids.value)[0]
  component_sg_ids = {
    mongodb  = data.aws_ssm_parameter.mongodb_sg_id.value
    redis    = data.aws_ssm_parameter.redis_sg_id.value
    mysql    = data.aws_ssm_parameter.mysql_sg_id.value
    rabbitmq = data.aws_ssm_parameter.rabbitmq_sg_id.value
  }
  account_id = data.aws_caller_identity.current.account_id
  zone_id = data.aws_route53_zone.hosted_zone.id
  domain_name = data.aws_route53_zone.hosted_zone.name
  common_tags = {
    Project     = "roboshop"
    Environment = "dev"
    Terraform   = true
  }
  
}