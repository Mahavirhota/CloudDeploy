data "aws_availability_zones" "available" {
  state = "available"
}

module "ecr" {
  source = "./modules/ecr"

  repository_name = "${var.project_name}-backend"
  environment     = var.environment
}
