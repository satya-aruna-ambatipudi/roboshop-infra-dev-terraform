module "vpc" {
    
    # source = "../../handson_terraform/daws92s/terraform-aws-vpc"
    source = "git::https://github.com/satya-aruna-ambatipudi/handson_terraform.git//daws92s/terraform-aws-vpc?ref=main"
    project = var.project
    environment = var.environment
    is_peering_required = true
}