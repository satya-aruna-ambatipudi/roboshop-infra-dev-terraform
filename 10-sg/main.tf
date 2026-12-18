module "sg" {
    for_each = toset(var.sg_names)
    source = "git::https://github.com/satya-aruna-ambatipudi/handson_terraform.git//daws92s/terraform-aws-sg?ref=main"
    project = var.project
    environment = var.environment
    sg_name = replace(each.value,"_","-")
    vpc_id = local.vpc_id
}   