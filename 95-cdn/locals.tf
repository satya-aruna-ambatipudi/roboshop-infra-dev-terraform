locals {
  common_name = "${ var.project }-${ var.environment }"
  common_tags = {
    Project     = "roboshop"
    Environment = "dev"
    Terraform   = true
  } 
}