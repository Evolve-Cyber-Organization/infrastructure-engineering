locals {
  # "ws" = built by the workspaces class, so names never clash with the stacks class
  name = "wordpress-ws-${var.environment}"
}
