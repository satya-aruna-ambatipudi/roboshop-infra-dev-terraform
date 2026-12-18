output "vpc_id" {
    value = module.vpc.vpc_id  
}

output "azs_info" {
    value = slice(module.vpc.azs_info.names,0,2)
}

output "private_subnet_ids" {
    value = module.vpc.private_subnet_ids
}

output "public_subnet_ids" {
    value = module.vpc.public_subnet_ids
}

output "database_subnet_ids" {
    value = module.vpc.database_subnet_ids
}