provider "azurerm" {
  features {
    # A Sentinel-onboarded workspace left soft-deleted blocks name reuse for 14 days; the E2E
    # applies and destroys the same names every run, so destroy must purge.
    log_analytics_workspace {
      permanently_delete_on_destroy = true
    }
  }

  # azurerm 5 registers no resource providers by default, so name the ones this example needs: the
  # workflow, its diagnostics, the action group and the alert rule, the Sentinel-onboarded workspace,
  # and the managed API and connection (registration is per subscription, so this covers azapi too).
  resource_providers_to_register = [
    "Microsoft.Insights",
    "Microsoft.Logic",
    "Microsoft.OperationalInsights",
    "Microsoft.SecurityInsights",
    "Microsoft.Web",
  ]

  storage_use_azuread = true
  use_oidc            = true
}

provider "azapi" {
  use_oidc = true
}
