mock "tfplan/v2" {
  module {
    source = "../../mocks/good-plan.sentinel"
  }
}

test {
  rules = {
    main = true
  }
}
