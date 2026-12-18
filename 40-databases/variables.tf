variable "project" {
    default = "roboshop"
}

variable "environment" {
    default = "dev"
}

variable "instance_type" {
    default = "t3.micro"
}

variable "db_components" {
    default = ["mongodb","redis","mysql","rabbitmq"]  
}
