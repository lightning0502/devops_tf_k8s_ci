# common env
locals {
  readonly_name = "ai-cp2-12-sun-eks"

  # IP, PORT
  all_cidr_ipv4 = "0.0.0.0/0"
  port_ssh_22 = 22 # SSH
  port_http_80 = 80 # HTTP
  port_https_443 = 443 # HTTPS
  port_8000 = 8000 # WEB -> WAS
  port_3306 = 3306 # WAS -> DB

  cpu_check_web_per = 50
  cpu_check_was_per = 60

  environment = {
    DEV = "dev"
    STG = "stg"
    PRD = "prd"
  }

  # for the Kubenetes
  cluster_name = "${local.readonly_name}-${local.environment.STG}" # 데이터 플레인의 클러스터 이름

  # 특정 IP로 지정해서 개발자 전용으로 가능함
  cluster_endpoint_public_access_cidr = [local.all_cidr_ipv4]

  availability_zone_char_array = ["a", "c"]
  
  # AZ + CIDR block 정의
  array_public_subnet = {
    for index, key in local.availability_zone_char_array : key => {
        AZ = local.availability_zones[index]
        CIDR = var.vpc_public_subnet_cidr[index]
    }
  }

  array_private_app_subnet = {
    for index, key in local.availability_zone_char_array : key => {
        AZ = local.availability_zones[index]
        CIDR = var.vpc_private_app_cidr[index]
    }
  }

  array_private_rds_subnet = {
    for index, key in local.availability_zone_char_array : key => {
        AZ = local.availability_zones[index]
        CIDR = var.vpc_private_db_cidr[index]
    }
  }

  aws_dot_com = ".amazonaws.com"

  common_tags = {
    Project     = "${local.readonly_name}-auto"
    Environment = "${local.environment.STG}"
    ManagedBy    = "Terraform"
  }

  # default_region = "ap-northeast-2" # 1번은 도쿄, 2번은 서울, 3 : 오사카
  default_region = "ap-southeast-1" # 싱가포르

  availability_zones = [
    "${local.default_region}a",
    # "${local.default_region}b", # t2 지원 안 함
    "${local.default_region}c",
    # "${local.default_region}d",
  ]



  # ECR image repository 관련
  ecr_repository = {
    WEB = aws_ecr_repository.ecr_web.name
    WAS = aws_ecr_repository.ecr_was.name
  }


  # EKS cluster 관련
  eks_policy = {
      cluster = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
      compute = "arn:aws:iam::aws:policy/AmazonEKSComputePolicy"
      block_storage = "arn:aws:iam::aws:policy/AmazonEKSBlockStoragePolicyV2"
      load_balancing = "arn:aws:iam::aws:policy/AmazonEKSLoadBalancingPolicy"
      networking = "arn:aws:iam::aws:policy/AmazonEKSNetworkingPolicy"
  }

  # worker node (EC2) 관련 + ECR pull 추가 정책
  eks_auto_policy = {
      worker = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodeMinimalPolicy"
      ecr = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryPullOnly"
  }


### EC2 instance 유형 #########################################################################
  ec2 = {
    # T2 계열 (구세대 범용 버스터블 - 프리티어 실습용)
    t2 = {
      nano    = "t2.nano"
      micro   = "t2.micro"
      small   = "t2.small"
      medium  = "t2.medium"
      large   = "t2.large"
      xlarge  = "t2.xlarge"
      two_xlarge = "t2.2xlarge"
    }

    # T3 계열 (범용 버스터블 - Intel)
    t3 = {
      nano    = "t3.nano"
      micro   = "t3.micro"
      small   = "t3.small"
      medium  = "t3.medium"
      large   = "t3.large"
      xlarge  = "t3.xlarge"
      two_xlarge = "t3.2xlarge" # 숫자로 시작하는 키(2xlarge)는 점(.) 접근 불가하므로 이름 조정
    }

    # T3a 계열 (AMD 기반 - T3 대비 저렴)
    t3a = {
      nano   = "t3a.nano"
      micro  = "t3a.micro"
      small  = "t3a.small"
      medium = "t3a.medium"
      large  = "t3a.large"
    }

    # T4g 계열 (ARM Graviton 기반 - 가성비)
    t4g = {
      nano   = "t4g.nano"
      micro  = "t4g.micro"
      small  = "t4g.small"
      medium = "t4g.medium"
      large  = "t4g.large"
    }

    # M6i 계열 (범용 고정 성능)
    m6i = {
      large   = "m6i.large"
      xlarge  = "m6i.xlarge"
      two_xlarge = "m6i.2xlarge"
    }

    # C6i 계열 (컴퓨팅 최적화)
    c6i = {
      large   = "c6i.large"
      xlarge  = "c6i.xlarge"
      two_xlarge = "c6i.2xlarge"
    }

    # R6i 계열 (메모리 최적화)
    r6i = {
      large   = "r6i.large"
      xlarge  = "r6i.xlarge"
      two_xlarge = "r6i.2xlarge"
    }
  }
}