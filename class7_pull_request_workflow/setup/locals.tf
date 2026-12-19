locals {
  # dev applies by itself after a merge. prod waits for a person to click "Confirm & apply".
  environments = {
    dev  = { auto_apply = true }
    prod = { auto_apply = false }
  }
}
