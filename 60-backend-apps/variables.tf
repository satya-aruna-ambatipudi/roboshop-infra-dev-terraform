variable "project" {
  default = "roboshop"
}

variable "environment" {
  default = "dev"
}

variable "instance_type" {
  default = "t3.micro"
}

variable "backend_components" {
  default = {
    catalogue  = "v4"
    # user    = 0
    # cart    = 1
    # shipping = 1
    # payment = 1
  }
}

variable "region" {
  default = "us-east-1"
}