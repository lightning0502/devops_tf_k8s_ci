# Elastic Kubernetes Service Cluster Role 생성
# 1. 정책 조회
data "aws_iam_policy_document" "eks_cluster_policy" {
    statement {
        effect = "Allow" # or Denied

        # 장책 조회 시 기본적인 고정 값!
        actions = [
            # EKS가 해당 role을 참고하여 권한을 사용하도록 허용
            "sts:AssumeRole",

            # role 참고 시 생성되는 임시 세션에 태그를 추가함
            "sts:TagSession" # 권한 제어, 요청 주체 식별, 감시 추적 등
        ] 

        # 각종 서비스 조회
        principals {
            type = "Service"
            # identifiers = ["ec2.amazonaws.com"] # 서비스_이름.amazonaws.com 가능!
            identifiers = ["eks${local.aws_dot_com}"]
        }
    }
}

# 2. 역할 생성
resource "aws_iam_role" "eks_cluster_role" {
    name = "${local.cluster_name}-cluster-role" # 고유한 값 필요
    assume_role_policy = data.aws_iam_policy_document.eks_cluster_policy.json
}

# 3. 추가 정책 및 role 연결
resource "aws_iam_role_policy_attachment" "eks_cluster_attachment" {
    for_each = local.eks_policy
    role = aws_iam_role.eks_cluster_role.name
    policy_arn = each.value

}


# Auto mode에서 컴퓨팅, 네트워킹, Load balancer, storage 처리 등을 관리하는 권한
# Elastic kubernetes Service Auto mote 생성
# 자동으로 생성되는 EC2가 관여 -> ECR pull 할 때 문제 없도록 권한 설정해야함.
data "aws_iam_policy_document" "eks_auto_cluster_policy" {
    statement {
        effect = "Allow" # or Denied

        # 장책 조회 시 기본적인 고정 값!
        actions = [
            "sts:AssumeRole",
            # "sts:TagSession" # 권한 제어, 요청 주체 식별, 감시 추적 등
        ] 

        # 각종 서비스 조회
        principals {
            type = "Service"
            identifiers = ["ec2${local.aws_dot_com}"] # 서비스_이름.amazonaws.com 가능!
            # identifiers = ["eks${local.aws_dot_com}"]
        }
    }
}

resource "aws_iam_role" "eks_auto_cluster_role" {
    name = "${local.cluster_name}-auto-cluster-role" # 고유한 값 필요
    assume_role_policy = data.aws_iam_policy_document.eks_auto_cluster_policy.json
}

resource "aws_iam_role_policy_attachment" "eks_auto_cluster_attachment" {
    for_each = local.eks_auto_policy
    role = aws_iam_role.eks_auto_cluster_role.name
    policy_arn = each.value
}