resource "aws_security_group" "private_rds" {
    vpc_id = aws_vpc.sun_vpc.id
    name = "${local.cluster_name}-security-group-rds"
    tags = {
      "Name" = upper("${local.cluster_name}-security-group-rds")
    }

    ingress {
        description = "EKS cluster access only"
        protocol = "tcp"
        from_port = local.port_3306
        to_port = local.port_3306

        # EKS에서 자동으로 생성한 보안그룹을 지정함
        security_groups = [ aws_eks_cluster.main_cluster.vpc_config[0].cluster_security_group_id ]
    }

    egress {
        protocol = "-1"
        from_port = 0
        to_port = 0
        cidr_blocks = ["${local.all_cidr_ipv4}"]
    }
}