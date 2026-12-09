# VPC
resource "aws_vpc" "sun_vpc" {
    tags = { Name = "${local.cluster_name}-VPC" }

    # IPv4 CIDR block
    cidr_block = var.vpc_cidr_block

    # 추가 구성 설정
    enable_dns_hostnames = true
    enable_dns_support = true
    enable_network_address_usage_metrics = true
}


# Internet gateway
# public internet gateway
resource "aws_internet_gateway" "igw_public" {
    tags = { Name = "${local.cluster_name}-igw-public" }
    vpc_id = aws_vpc.sun_vpc.id # 소속
}


# subnet
resource "aws_subnet" "public_subnet" {
    # IPv4 CIDR block n개 준비 -> multi AZ, tag 순서대로 구성
    for_each = local.array_public_subnet

    # AZ(가용 영역) 지정, 각 region에 존재하는 subnet(a, c)을 꼭 지정해줘야함!
    availability_zone = each.value.AZ
    cidr_block = each.value.CIDR

    # public IP 할당 (map type으로 관리 on + default == false)
    map_public_ip_on_launch = true

    # 암묵적 의존성 on -> 서브넷은 반드시 VPC 소속이여야함
    vpc_id = aws_vpc.sun_vpc.id

    tags = {
        Name = "${local.cluster_name}-public-subnet-${upper(each.key)}"

        # kubernetes custom tag
        "kubernetes.io/role/elb" = "1"
    }
}
resource "aws_subnet" "private_subnet_app" {
    # IPv4 CIDR block n개 준비 -> multi AZ, tag 순서대로 구성
    for_each = local.array_private_app_subnet

    # AZ(가용 영역) 지정, 각 region에 존재하는 subnet(a, c)을 꼭 지정해줘야함!
    availability_zone = each.value.AZ
    cidr_block = each.value.CIDR

    # 암묵적 의존성 on -> 서브넷은 반드시 VPC 소속이여야함
    vpc_id = aws_vpc.sun_vpc.id

    tags = {
        Name = "${local.cluster_name}-private-subnet-app-${upper(each.key)}"

        # kubernetes custom tag
        "kubernetes.io/role/internal-elb" = "1"
    }
}
resource "aws_subnet" "private_subnet_rds" {
    # IPv4 CIDR block n개 준비 -> multi AZ, tag 순서대로 구성
    for_each = local.array_private_rds_subnet

    # AZ(가용 영역) 지정, 각 region에 존재하는 subnet(a, c)을 꼭 지정해줘야함!
    availability_zone = each.value.AZ
    cidr_block = each.value.CIDR

    # 암묵적 의존성 on -> 서브넷은 반드시 VPC 소속이여야함
    vpc_id = aws_vpc.sun_vpc.id

    tags = {
        Name = "${local.cluster_name}-private-subnet-rds-${upper(each.key)}"
    }
}



# NAT gateway
resource "aws_eip" "private_nat_elastic_ip" {
    for_each = {
        for key, subnet in local.array_public_subnet : key => subnet
        if key == "a"
    }
    domain = "vpc"
    tags = {
        Name = "${local.cluster_name}-elastic-ip-${upper(each.key)}"
    }
}
resource "aws_nat_gateway" "nat_gateway" {
    for_each = {
        for key, subnet in local.array_public_subnet : key => subnet
        if key == "a"
    }
    allocation_id = aws_eip.private_nat_elastic_ip["a"].id
    subnet_id = aws_subnet.public_subnet["a"].id # local이 아니라 실제 aws_subnet 리소스에서 .id 참조
    tags = { Name = "${local.cluster_name}-nat-gateway-${upper(each.key)}" }

    # IGW가 먼저 생성된 후 NAT 게이트웨이를 만들도록 명시적 의존성 추가
    depends_on = [aws_internet_gateway.igw_public]
}



# public route table / association
resource "aws_route_table" "public_route_table" {
    tags = { Name = "${local.cluster_name}-public-route-table" }
    vpc_id = aws_vpc.sun_vpc.id # 소속

    # route table <--> internet gateway 연결부
    route {
        cidr_block = "${local.all_cidr_ipv4}"
        gateway_id = aws_internet_gateway.igw_public.id
    }
}
resource "aws_route_table_association" "public_association" {
    # for_each 멀티로 구성
    for_each = aws_subnet.public_subnet
    subnet_id = each.value.id
    route_table_id = aws_route_table.public_route_table.id
}


# private route table / association
resource "aws_route_table" "private_route_table_app" {
    tags = { Name = "${local.cluster_name}-private-route-table-app-${upper(each.key)}" }
    vpc_id = aws_vpc.sun_vpc.id # 소속

    for_each = local.array_private_app_subnet

    # route table <--> private NAT gateway 연결부
    route {
        cidr_block = "${local.all_cidr_ipv4}"

        # private NAT으로 설정
        nat_gateway_id = aws_nat_gateway.nat_gateway["a"].id # gateway_id -> nat_gateway_id
    }
}
resource "aws_route_table_association" "private_app_association" {
    # for_each 멀티로 구성
    for_each = aws_subnet.private_subnet_app
    subnet_id = each.value.id
    route_table_id = aws_route_table.private_route_table_app[each.key].id
}
resource "aws_route_table" "private_route_table_rds" {
    tags = { Name = "${local.cluster_name}-private-route-table-rds-${upper(each.key)}" }

    for_each = local.array_private_rds_subnet # app -> rds로 수정
    vpc_id = aws_vpc.sun_vpc.id # 소속

    # route table <--> private NAT gateway 연결부 (완전 격리 DB 의도라면 이 route 블록 제거)
    route {
        cidr_block = "${local.all_cidr_ipv4}"

        # private NAT으로 설정
        nat_gateway_id = aws_nat_gateway.nat_gateway["a"].id # gateway_id -> nat_gateway_id
    }
}
resource "aws_route_table_association" "private_rds_association" {
    for_each = aws_subnet.private_subnet_rds
    subnet_id = each.value.id
    route_table_id = aws_route_table.private_route_table_rds[each.key].id
}