/**
 * Cloud Monitoring Alert Policies — Study Notes
 *
 * Learning: Managing alerts as Terraform code means:
 * - Alert changes go through code review
 * - You can see the history of alert threshold changes in git
 * - Easy to replicate alerts across environments
 *
 * Two alerts I find most useful for GKE:
 * 1. Node CPU pressure — early warning before pods get throttled
 * 2. Pod restart rate — catches crash loops before users notice
 */

resource "google_monitoring_alert_policy" "node_cpu_high" {
  project      = var.project_id
  display_name = "GKE — Node CPU > 85% for 5 minutes"
  combiner     = "OR"

  conditions {
    display_name = "CPU utilization above 85%"
    condition_threshold {
      filter          = "resource.type=\"k8s_node\" AND metric.type=\"kubernetes.io/node/cpu/allocatable_utilization\""
      duration        = "300s"
      comparison      = "COMPARISON_GT"
      threshold_value = 0.85
      aggregations {
        alignment_period   = "60s"
        per_series_aligner = "ALIGN_MEAN"
      }
    }
  }
  notification_channels = [var.pagerduty_channel]
  severity              = "CRITICAL"
}

resource "google_monitoring_alert_policy" "pod_restart_rate" {
  project      = var.project_id
  display_name = "GKE — Pod restart rate > 5 in 10 minutes"
  combiner     = "OR"

  conditions {
    display_name = "Pod restarting too frequently"
    condition_threshold {
      filter          = "resource.type=\"k8s_container\" AND metric.type=\"kubernetes.io/container/restart_count\""
      duration        = "0s"
      comparison      = "COMPARISON_GT"
      threshold_value = 5
      aggregations {
        alignment_period     = "600s"
        per_series_aligner   = "ALIGN_DELTA"
        cross_series_reducer = "REDUCE_SUM"
        group_by_fields      = ["resource.labels.pod_name", "resource.labels.namespace_name"]
      }
    }
  }
  notification_channels = [var.slack_channel]
  severity              = "WARNING"
}

variable "project_id"       { type = string }
variable "pagerduty_channel" { type = string }
variable "slack_channel"    { type = string }
