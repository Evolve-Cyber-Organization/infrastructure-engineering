# The policies in this set and how strict each one is.
#   advisory        = warn only, the run continues
#   soft-mandatory  = the run stops, but an owner can override it
#   hard-mandatory  = the run stops, no override
# The HCP Terraform Free plan allows 1 policy set, 5 policies, and only 1 mandatory policy.

policy "allowed-instance-types" {
  source            = "./allowed-instance-types.sentinel"
  enforcement_level = "soft-mandatory"
}

policy "rds-not-public" {
  source            = "./rds-not-public.sentinel"
  enforcement_level = "advisory"
}

policy "rds-encrypted" {
  source            = "./rds-encrypted.sentinel"
  enforcement_level = "advisory"
}
