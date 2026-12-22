locals {
  zone_id = data.aws_route53_zone.hosted_zone.id
  domain_name = data.aws_route53_zone.hosted_zone.name
  common_name = "${ var.project }-${ var.environment }"
  common_tags = {
    Project     = "roboshop"
    Environment = "dev"
    Terraform   = true
  } 
}