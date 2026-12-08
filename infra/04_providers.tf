# 공급자
provider "aws" {
    region = local.default_region

    default_tags {
      tags = local.common_tags
    }
}