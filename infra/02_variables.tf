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


variable "github_owner_id" {
    default = ""
    description = "Github Repository Owner ID"
}

variable "github_ci_repository_id" {
    default = ""
    description = "Github Repository ID"
}

variable "github_owner" {
    type = string
}

variable "github_ci_repository" {
    type = string
}

variable "github_ci_branch" {
    type = string
}

variable "is_create_github_oidc_provider" {
    description = "AWS 계정에서 Github OIDC provider를 생성할지에 대한 여부, 이미 존재하면 false로 해야 에러가 발생하지 않음"
    default = false
    type = bool
}

variable "is_enable_github_actions_ci" {
    description = "Github Actions OIDC, ECR push role 생성시 사용 여부"
    type = bool
    default = true
}