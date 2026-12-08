# WEB ECR repository
resource "aws_ecr_repository" "ecr_web" {
    name = "${local.cluster_name}/ecr-web"

    # 같은 태그 이름을 사용할 수 있음 (push 가능)
    image_tag_mutability = "MUTABLE" # or "IMMUTABLE"도 사용 가능
    
    # terraform destroy 명령 시 image도 영향 받는가?
    force_delete = true

    # push 시, 알려진 취약점 자동 검사 체크 여부
    image_scanning_configuration { scan_on_push = true }

    tags = {
        Name = "${local.cluster_name}-ecr-web-repository"
    }
}


# WAS ECR repository
resource "aws_ecr_repository" "ecr_was" {
    name = "${local.cluster_name}/ecr-was"

    # 같은 태그 이름을 사용할 수 있음 (push 가능)
    image_tag_mutability = "MUTABLE" # or "IMMUTABLE"도 사용 가능
    
    # terraform destroy 명령 시 image도 영향 받는지 여부
    force_delete = true

    # push 시, 알려진 취약점 자동 검사 체크 여부
    image_scanning_configuration { scan_on_push = true }

    tags = {
        Name = "${local.cluster_name}-ecr-was-repository"
    }
}


# ECR repository Lifecycle 정책 및 저장소 정책
resource "aws_ecr_lifecycle_policy" "ecr_lifecycle_policy" {
    for_each = local.ecr_repository
    repository = each.value
    policy = jsonencode({
        rules = [{
            description = "최신 이미지룰 최대 10개만 유지한다!"

            # lifecycle 규칙 실행 우선순위
            rulePriority = 1

            # 선택
            selection = {
                # 태그 존재여부 상관없다. 모든 이미지 대상
                tagStatus = "any"

                # 최대 수량
                countNumber = 10

                # 저장된 이미지 개수가 초과하면 오래된 이미지를 제외
                countType = "imageCountMoreThan"
            }

            # 오래된 이미지 만료시켜서 삭제
            action = { type = "expire" }
        }]
    })
}