locals {
  # One workspace per layer. Each reads its own folder.
  layers = ["infrastructure", "database", "application"]

  # Variables every workspace gets
  common_vars = {
    environment = var.environment
    region      = var.region
  }

  # One entry per (workspace, variable)
  workspace_vars = merge(
    { for pair in setproduct(local.layers, keys(local.common_vars)) :
      "${pair[0]}/${pair[1]}" => { layer = pair[0], key = pair[1], value = local.common_vars[pair[1]] }
    },
    { "infrastructure/vpc_cidr" = { layer = "infrastructure", key = "vpc_cidr", value = var.vpc_cidr } },
  )
}
