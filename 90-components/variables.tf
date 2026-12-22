variable "project" {
  default = "roboshop"
}

variable "environment" {
  default = "dev"
}

variable "components" {
    default = {
      user = {
        rule_priority = 20
        app_version = "v4"
      }
      cart = {
        rule_priority = 30
        app_version = "v4"
      }
      shipping = {
        rule_priority = 40
        app_version = "v4"
      }
      payment = {
        rule_priority = 50
        app_version = "v4"
      }
      frontend = {
        rule_priority = 60
        app_version = "v4"
      }
    }
}

variable "region" {
  default = "us-east-1"
}

variable "app_version" {
    type = string
    default = "v4"
}

variable "rule_priority" {
  type = number
}