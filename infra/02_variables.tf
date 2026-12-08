# common environment

variable "vpc_cidr_block" {
    default = "10.0.0.0/16" # *.* 고정
    type = string
}

variable "vpc_public_subnet_cidr" {
    default = ["10.0.1.0/24", "10.0.2.0/24"]
    type = list(string)
}

variable "vpc_private_app_cidr" { # WEB, WAS
    default = ["10.0.11.0/24", "10.0.12.0/24"]
    description = "Pod only private subnet CIDR"
    type = list(string)
}

variable "vpc_private_db_cidr" {
    default = ["10.0.21.0/24", "10.0.22.0/24"]
    description = "RDS only private subnet CIDR"
    type = list(string)
}

variable "kubernetes_version" {
    default = "1.37"
    description = "LTS 버전인지? 체크용"
    type = string
}