mock "tfplan/v2" {
  module {
    source = "../../mocks/bad-plan.sentinel"
  }
}

test {
  rules = {
    main = false
  }
}
