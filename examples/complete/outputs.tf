output "action_group_ids" {
  description = "The action group the storm rule notifies."
  value       = module.action_group.ids
}

output "storm_rule_id" {
  description = "The scheduled query rule detecting the storm."
  value       = module.alerts.scheduled_query_alert_ids["Alert_storm_-_SecurityIncident_volume_over_threshold"]
}

output "workflow_ids" {
  description = "Map of workflow name to resource id."
  value       = module.logic_app_workflow.ids
}
