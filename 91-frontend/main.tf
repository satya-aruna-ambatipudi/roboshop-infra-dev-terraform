module "frontend" {
  source = "../../terraform-roboshop-backend"
  project = var.project
  environment = var.environment
  component = "frontend"
  app_version = "v4"
  rule_priority = 10 
}