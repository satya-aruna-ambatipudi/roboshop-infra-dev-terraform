resource "aws_route53_record" "db_r53" {
  for_each = var.db_components
  zone_id = local.zone_id
  name    = "${each.key}-${var.environment}.${local.domain_name}"
  type    = "A"
  ttl     = 1
  records = [aws_instance.db_component[each.key].private_ip]
  allow_overwrite = true
}
