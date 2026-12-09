# Task 7 – Site Reliability Engineering (SRE)

## 1. Objective

Implement basic Site Reliability Engineering (SRE) practices to monitor the deployed web application and its EC2 infrastructure, detect service degradation, send alerts, and document an incident-response process.

## 2. Architecture

The monitoring stack runs locally on the Kali Linux workstation using Docker Compose. This avoids adding monitoring workloads to the small EC2 application instance.

### Components

- **Prometheus:** Collects metrics and evaluates alerting rules.
- **Grafana:** Displays application availability, response time, and EC2 resource metrics.
- **Blackbox Exporter:** Probes the application's HTTP health endpoint.
- **Alertmanager:** Groups and routes firing and resolved alerts to Telegram.
- **Node Exporter:** Exposes EC2 host metrics.
- **AWS Systems Manager (SSM):** Provides a private port-forwarding tunnel from local port 19100 to Node Exporter on EC2 port 9100.

### Monitoring flow

1. Prometheus scrapes Blackbox Exporter and Node Exporter.
2. Blackbox Exporter checks the deployed application's `/health` endpoint.
3. Prometheus evaluates the configured alert rules.
4. Alertmanager routes notifications to the dedicated Telegram bot.
5. Grafana queries Prometheus to display monitoring data.

Node Exporter listens on `127.0.0.1:9100` on EC2. Its port is not exposed publicly. SSM forwards local port `19100` to the EC2 exporter.

## 3. Monitored Services and Metrics

| Target | Monitoring purpose |
|---|---|
| Prometheus | Monitoring system availability |
| Blackbox Exporter | HTTP probe availability |
| Application health endpoint | Application and database health |
| Node Exporter | EC2 CPU, memory and filesystem metrics |

Application health endpoint:

`http://107.21.121.128/health`

Node Exporter target:

`127.0.0.1:19100`

## 4. Alerting Rules

Six alert rules are configured in `prometheus/alert_rules.yml`.

| Alert | Condition | Duration |
|---|---|---|
| ApplicationHealthCheckFailed | HTTP probe fails (`probe_success == 0`) | 2 minutes |
| ApplicationResponseSlow | Response time exceeds 2 seconds | 5 minutes |
| NodeExporterUnavailable | Node Exporter target is down (`up == 0`) | 2 minutes |
| HighCPUUsage | CPU utilization exceeds 85% | 5 minutes |
| LowAvailableMemory | Available memory falls below 100 MiB | 5 minutes |
| LowDiskSpace | Root filesystem available space falls below 15% | 5 minutes |

Alertmanager sends both firing and resolved notifications to the dedicated Telegram bot. Notifications are grouped by alert name and instance.

## 5. Grafana Dashboard

The dashboard configuration is stored in:

`task7-sre-dashboard.json`

It displays:

- Application availability
- Application response time
- EC2 CPU utilization
- EC2 available memory
- EC2 memory utilization
- EC2 root filesystem usage

Local service addresses:

- Grafana: `http://127.0.0.1:3000`
- Prometheus: `http://127.0.0.1:9090`
- Alertmanager: `http://127.0.0.1:9093`
- Blackbox Exporter: `http://127.0.0.1:9115`

## 6. Starting and Operating the Monitoring Stack

From the Task7 directory, validate and start the monitoring services:

```bash
docker compose config --quiet
docker compose up -d
docker compose ps
```

Check service readiness:

```bash
curl -fsS http://127.0.0.1:9090/-/ready
curl -fsS http://127.0.0.1:9093/-/ready
curl -fsS http://127.0.0.1:3000/api/health
curl -fsS http://127.0.0.1:9115/
```

### Establishing the SSM Tunnel

The SSM tunnel must remain open for Prometheus to collect EC2 metrics.

Run this command in a separate terminal:

```bash
aws ssm start-session \
  --target i-07bc2fa425c23d1e6 \
  --document-name AWS-StartPortForwardingSession \
  --parameters '{"portNumber":["9100"],"localPortNumber":["19100"]}' \
  --region us-east-1
```

Verify the tunnel:

```bash
curl -fsS http://127.0.0.1:19100/metrics >/dev/null \
  && echo "Node Exporter is reachable"
```

If the internet connection or SSM session is interrupted, reconnect the tunnel and verify that Prometheus reports the Node Exporter target as up.

To stop the monitoring stack:

```bash
docker compose down
```

This stops the containers but preserves named volumes. Do not use `-v` unless intentionally deleting monitoring data.

## 7. Incident Response Procedure

The following procedure is used when an alert is received.

### Step 1 – Detection and Acknowledgement

- Receive the firing alert through Telegram.
- Record the alert name, severity, time, affected target and description.
- Check the Grafana dashboard and Prometheus alert state.

### Step 2 – Investigation

For application health alerts, check the application endpoint:

```bash
curl -i http://107.21.121.128/health
```

Check application and web-server services through AWS Systems Manager:

```bash
sudo systemctl status assessment-notes
sudo systemctl status nginx
sudo journalctl -u assessment-notes -n 100 --no-pager
```

For EC2 metrics alerts:

- Check whether the SSM tunnel is active.
- Test `http://127.0.0.1:19100/metrics`.
- Check the Node Exporter service on EC2:

```bash
sudo systemctl status node_exporter
sudo journalctl -u node_exporter -n 100 --no-pager
```

For resource alerts, inspect CPU, memory and filesystem metrics in Grafana and on the EC2 host.

### Step 3 – Mitigation

- Restore connectivity if the SSM tunnel is unavailable.
- Restart a failed service only after identifying the relevant failure.
- Address resource pressure or application errors based on the evidence.
- Preserve logs and avoid destructive changes during investigation.

### Step 4 – Recovery Verification

- Confirm the application health endpoint returns HTTP 200.
- Confirm the Node Exporter endpoint is reachable.
- Confirm Prometheus reports the relevant target as up.
- Check that the firing alert clears.
- Confirm receipt of the resolved Telegram notification.

### Step 5 – Incident Recording and Review

Record:

- Incident start and resolution times.
- Alert and affected service.
- User or service impact.
- Observed cause.
- Investigation and mitigation actions.
- Follow-up actions to prevent recurrence.

## 8. Verification and Test Evidence

The implementation was tested with the following checks:

- Docker Compose configuration validation.
- Prometheus configuration and alert-rule validation.
- Prometheus, Alertmanager, Blackbox Exporter and Grafana readiness checks.
- Prometheus scrape-target and query verification.
- Grafana dashboard imported and verified to display live metrics.
- Telegram firing and resolved notifications successfully delivered.
- A temporary Prometheus test rule was used to verify the complete Prometheus-to-Alertmanager-to-Telegram notification path. The test rule was removed after verification.
- A connectivity interruption caused Node Exporter and application health alerts. The alerts subsequently resolved after connectivity recovered.

The temporary test rule is not part of the final configuration. The six original alert rules remain configured.

## 9. Design Trade-offs and Limitations

- The monitoring stack runs on the local workstation rather than a separate always-on monitoring server. Monitoring therefore depends on the workstation and its internet connection being available.
- EC2 infrastructure metrics depend on the SSM port-forwarding session remaining active.
- The application health probe is independent of the SSM tunnel.
- Telegram is used as the notification channel. The assessment does not prescribe a specific notification provider.
- This implementation provides basic monitoring and alerting; it is not a highly available production monitoring architecture.

## 10. Security

- Node Exporter is bound to localhost on EC2 and is not publicly exposed.
- AWS Systems Manager is used instead of opening a public Node Exporter port.
- Grafana credentials and the Telegram bot token are stored locally and excluded from Git.
- Monitoring data is stored in Docker named volumes.
- The monitoring configuration and dashboard are maintained in the assessment repository.

## 11. Screenshot Evidence

The following screenshots provide visual evidence of the monitoring and alerting implementation.

### Grafana SRE Dashboard

![Grafana SRE dashboard](screenshots/dashboard.png)

The dashboard displays application availability, application response time, and EC2 CPU utilization. The dashboard configuration also includes EC2 memory and root filesystem monitoring panels.

### Telegram Alert Notifications

![Telegram SRE alerts](screenshots/telegram-bot.png)

The screenshot demonstrates Telegram delivery of firing and resolved notifications, including application health and Node Exporter availability alerts.

These screenshots complement the configuration files and verification results documented above.
