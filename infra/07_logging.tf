# Elastic Kubernetes Service Cluster 관련 control plane log를 Cloudwatch에 7일간 저장
# log 저장 / 관리 / 조회 -> 모니터링 분석 가능
resource "aws_cloudwatch_log_group" "eks_log_group" {
    name = "/aws/eks/${local.cluster_name}/cluster"
    retention_in_days = 7
    tags = {
        "Name" = "${local.cluster_name}-cluster-log"
    }
}