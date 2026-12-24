policytest {
  targets = ["logic_app_workflow.policy.hcl"]
}

# What the module builds when only the required inputs are given.
resource "azurerm_logic_app_workflow" "module_defaults" {
  attrs = {
    workflow_parameters = {}
  }
}

# What the module builds from one typed parameter with a default and one secret.
resource "azurerm_logic_app_workflow" "typed_parameters" {
  attrs = {
    workflow_parameters = {
      severity    = "{\"type\":\"String\",\"defaultValue\":\"High\",\"allowedValues\":[\"High\",\"Low\"]}"
      webhook_url = "{\"type\":\"SecureString\",\"metadata\":{\"description\":\"Where to post.\"}}"
    }
  }
}

# The designer needs a default to show the parameter. An empty one holds no secret.
resource "azurerm_logic_app_workflow" "empty_defaults" {
  attrs = {
    workflow_parameters = {
      webhook_url = "{\"type\":\"SecureString\",\"defaultValue\":\"\",\"allowedValues\":[]}"
      credentials = "{\"type\":\"SecureObject\",\"defaultValue\":{}}"
    }
  }
}

resource "azurerm_logic_app_workflow" "no_parameters" {
  attrs = {
    workflow_parameters = null
  }
}

resource "azurerm_logic_app_workflow" "secret_as_default" {
  expect_failure = true
  attrs = {
    workflow_parameters = {
      webhook_url = "{\"type\":\"SecureString\",\"defaultValue\":\"example\"}"
    }
  }
}

resource "azurerm_logic_app_workflow" "secret_object_as_default" {
  expect_failure = true
  attrs = {
    workflow_parameters = {
      credentials = "{\"type\":\"SecureObject\",\"defaultValue\":{\"password\":\"example\"}}"
    }
  }
}

resource "azurerm_logic_app_workflow" "secret_as_allowed_value" {
  expect_failure = true
  attrs = {
    workflow_parameters = {
      webhook_url = "{\"type\":\"SecureString\",\"allowedValues\":[\"example\"]}"
    }
  }
}

# Azure takes the parameter type in any case, and so does the policy.
resource "azurerm_logic_app_workflow" "type_in_lower_case" {
  expect_failure = true
  attrs = {
    workflow_parameters = {
      severity    = "{\"type\":\"String\",\"defaultValue\":\"High\"}"
      webhook_url = "{\"type\":\"securestring\",\"defaultValue\":\"example\"}"
    }
  }
}
