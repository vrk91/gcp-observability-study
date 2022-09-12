# GCP Observability Study

> ⚠️ **Learning Project** — Personal study of the EFK stack, Prometheus,
> Grafana, and Cloud Monitoring on GCP/Kubernetes. Not production code.

## What This Covers

| Directory | What I Studied |
|-----------|---------------|
| `kubernetes/fluentd/` | DaemonSet log collection — why DaemonSet, Fluentd vs alternatives |
| `helm/prometheus/` | kube-prometheus-stack values, AlertManager routing, grouping |
| `terraform/alerts/` | Alert policies as code — CPU, pod restarts |

## Key Things I Learned

**DaemonSets for log collection:** One pod per node, automatically. Logs from
/var/log/containers get forwarded to Elasticsearch via Fluentd.

**Why group Alertmanager notifications?** During an incident, 50 alerts
firing at once drowns the on-call engineer. Group by [alertname, namespace]
so you get one notification per problem, not one per pod.

**Terraform for alert policies:** Threshold changes should be code-reviewed.
"Why did someone change the CPU alert from 80% to 95%?" is answerable in git.

## Resources
- [kube-prometheus-stack](https://github.com/prometheus-community/helm-charts/tree/main/charts/kube-prometheus-stack)
- [Cloud Monitoring alerting docs](https://cloud.google.com/monitoring/alerts)
- [Fluentd Kubernetes DaemonSet](https://github.com/fluent/fluentd-kubernetes-daemonset)
