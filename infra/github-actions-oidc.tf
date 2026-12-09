# OpenID Connect 설정

# 어떤 사용자가 사용 및 실행중인지 조회
data "aws_caller_identity" "current_user" {}

# AWS 영역 구분값 조회
data "aws_partition" "current_partition" {}


# OICD 발급하는 공급자의 Amazon Resource Name 생성
locals {
    github_actions_oidc_provider_arn = "arn:${data.aws_partition.current_partition.partition}:iam::${data.aws_caller_identity.current_user.account_id}:oidc-provider/token.actions.githubusercontent.com"
    
    # IAM role에서 사용하는 github repository 주소 (소유자, 저장소, branch 등)
    github_actions_ci_subject = "repo:${var.github_owner}@${var.github_owner_id}/${var.github_ci_repository}@${var.github_ci_repository_id}:ref:refs/heads/${var.github_ci_branch}"
}


# OIDC Provider -> IAM Role 연결 -> Github Actions 권한 부여
resource "aws_iam_openid_connect_provider" "github_actions_oidc" {
    count = (var.is_enable_github_actions_ci && var.is_create_github_oidc_provider) ? 1 : 0
    url = "https://token.actions.githubusercontent.com" # 발급처 주소
    client_id_list = [ "sts.amazonaws.com" ]
    tags = {
        Name = "${local.cluster_name}-github-actions-oidc"
    }
}

# OIDC policy
data "aws_iam_policy_document" "github_actions_ci_assume" {
    count = var.is_enable_github_actions_ci ? 1 : 0

    statement {
        # 정책 이름
        sid = "GitHubActionsAssumeRole"

        # 허가 여부 (or Denied)
        effect = "Allow"

        # IAM Role 임시 자격 증명 발급 서비스 이름
        actions = ["sts:AssumeRoleWithWebIdentity"]

        # 외부 발급 기관의 신뢰 설정
        principals {
            type = "Federated"
            identifiers = [local.github_actions_oidc_provider_arn]
        }

        # 조건 : 서비스용 토큰이 다를경우 발급 거부
        condition {
            test = "StringEquals"
            variable = "token.actions.githubusercontent.com:aud"
            values = ["sts.amazonaws.com"]
        }

        # 조건 : 저장소와 브랜치가 다를 때 발급 거부
        condition {
            test = "StringEquals"
            variable = "token.actions.githubusercontent.com:sub"
            values = [local.github_actions_ci_subject]
        }
    }
}


# Role 구성 (토큰 생성, ECR 접속 및 push, etc...)
resource "aws_iam_role" "github_actions_role" {
    count = var.is_enable_github_actions_ci ? 1 : 0
    name = "${local.cluster_name}-github-actions-ci-role"
    assume_role_policy = data.aws_iam_policy_document.github_actions_ci_assume[0].json
}

data "aws_iam_policy_document" "github_actions_ci" {
    count = var.is_enable_github_actions_ci ? 1 : 0

    statement {
        sid       = "ECRLogin"
        effect    = "Allow"
        actions   = ["ecr:GetAuthorizationToken"]
        resources = ["*"]
    }

    statement {
        # ECR push
        sid    = "PushApplicationImages"
        effect = "Allow"

        actions = [
            "ecr:BatchCheckLayerAvailability",  # 동일 이미지 체크
            "ecr:BatchGetImage",                # 기존 이미지 조회 
            "ecr:CompleteLayerUpload",          # 이미지 업로드 완료
            "ecr:DescribeImages",               # 등록된 이미지 태그 조회
            "ecr:GetDownloadUrlForLayer",       # 이미지 다운로드 주소 조회
            "ecr:InitiateLayerUpload",          # 이미지 업로드 시작
            "ecr:PutImage",                     # 이미지 매니페스트 + 태그 등록
            "ecr:UploadLayerPart"               # 이미지를 쪼개서 부분 업로드
        ]

        # 특정 리소스만 권한 부여 -> 위의 이미지는 WEB, WAS only로 선언
        resources = [
            aws_ecr_repository.ecr_was.arn,
            aws_ecr_repository.ecr_web.arn,
        ]
    }
}

resource "aws_iam_role_policy" "github_actions_policy" {
    count = var.is_enable_github_actions_ci ? 1 : 0
    name = "${local.cluster_name}-ecr-push-policy"

    # role 연결
    role = aws_iam_role.github_actions_role[0].id

    # 정책 연결
    policy = data.aws_iam_policy_document.github_actions_ci[0].json
}



# 출력
output "aws_caller_identity" {
    value = data.aws_caller_identity.current_user.account_id
}

output "github_actions_oidc_provider_arn" {
    value = local.github_actions_oidc_provider_arn
}

output "aws_partition" {
    value = data.aws_partition.current_partition.partition
}

output "github_actions_ci_subject" {
    value = local.github_actions_ci_subject
}