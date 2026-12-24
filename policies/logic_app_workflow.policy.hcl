# Keeps secrets out of the definition of a Consumption Logic App. In an HCP Terraform or Terraform
# Enterprise policy set this checks every azurerm_logic_app_workflow in a plan, whichever module or
# resource block it comes from. Triggers and actions are resources of their own and are not checked.
policy {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 5.0.0, < 6.0.0"
    }
  }
}

resource_policy "azurerm_logic_app_workflow" "secrets_not_in_definition" {
  enforcement_level = "advisory"

  locals {
    # Each definition is a JSON string.
    parameters  = attrs.workflow_parameters != null ? attrs.workflow_parameters : {}
    definitions = [for definition in local.parameters : core::jsondecode(definition)]
    secure = [
      for definition in local.definitions : definition
      if core::contains(["securestring", "secureobject"], core::lower(core::try(definition.type, "")))
    ]
    # An empty default holds no secret, and the designer needs one to show the parameter.
    without_default        = core::alltrue([for definition in local.secure : core::contains(["null", "\"\"", "{}"], core::jsonencode(core::try(definition.defaultValue, null)))])
    without_allowed_values = core::alltrue([for definition in local.secure : core::contains(["null", "[]"], core::jsonencode(core::try(definition.allowedValues, null)))])
  }

  enforce {
    condition     = core::alltrue([local.without_default, local.without_allowed_values])
    error_message = "Remove defaultValue and allowedValues from the SecureString and SecureObject parameters in workflow_parameters, so that no secret is written into the workflow definition. Give the value in parameters."
  }
}
