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
    default = {
        mongodb = 0
        redis = 0
        mysql = 1
        rabbitmq = 1
    }
}

variable "region" {
    default = "us-east-1"  
}