resource "aws_ssm_parameter" "sg_id" {
  for_each = toset(var.sg_names)
  name  = "/${var.project}/${var.environment}/${each.value}_sg_id"
  type  = "String"
  value = module.sg[each.key].sg_id
  overwrite = true
}