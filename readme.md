# Linux Server Administration, Automation & Monitoring on AWS

A practical Linux system administration and monitoring project built on **AWS EC2 Ubuntu**. This project uses Bash scripts and Cron to automate server health checks, service monitoring, and system auditing. AWS CloudWatch collects system metrics and application logs, while CloudWatch Alarms and Amazon SNS provide email notifications when resource utilization crosses configured thresholds.

## Project Overview

The goal of this project is to practice Linux system administration, Bash automation, scheduled tasks, cloud monitoring, and alerting using AWS services.

The Ubuntu EC2 instance is monitored through locally executed scripts and the Amazon CloudWatch Agent. Monitoring data is sent to CloudWatch, where dashboards provide visibility into server performance and alarms detect resource usage issues.

## Architecture

See [Architecture Documentation](docs/architecture.md) for the system architecture diagram and component explanations.

## Technologies Used

| Category | Technologies |
|---|---|
| Cloud Platform | AWS |
| Operating System | Ubuntu Linux |
| Compute | Amazon EC2 |
| Scripting | Bash |
| Scheduling | Cron |
| Monitoring | Amazon CloudWatch |
| Metrics and Logs Collection | Amazon CloudWatch Agent |
| Notifications | Amazon SNS |
| Access Management | AWS IAM Role |
| Version Control | Git and GitHub |

## Project Features

### 1. Linux Server Administration

- Provisioned and managed an Ubuntu Linux server on Amazon EC2.
- Practiced Linux user and group management.
- Managed file permissions and sudo privileges.
- Worked with processes, memory, disks, partitions, filesystems, LVM, and RAID.
- Monitored Linux services using `systemctl`.

### 2. Automated Server Health Monitoring

Created a Bash script (`health_check.sh`) to monitor:

- CPU utilization.
- Memory utilization.
- Disk utilization.
- Inode usage.
- Server hostname and uptime.

The script checks resource utilization against warning and critical thresholds and records the results in a log file.

### 3. Disk Monitoring

Created a separate Bash script (`disk_monitor.sh`) to practice disk usage monitoring and reporting.

### 4. Linux Service Monitoring

Created `service_monitor.sh` to check the status of selected Linux services, including:

- SSH
- Cron

The script reports whether each service is active and records the results in a log file.

### 5. Linux System Auditing

Created `system_audit.sh` to perform basic system audits, including:

- Identifying users with interactive login shells.
- Reviewing users belonging to the sudo group.
- Displaying group memberships of interactive users.
- Checking for failed systemd services.

The audit results are recorded in a log file.

### 6. Task Automation Using Cron

Cron schedules the monitoring scripts so they execute automatically without requiring an open terminal session.

Current intended schedules:

| Script | Schedule |
|---|---|
| `health_check.sh` | Every 5 minutes |
| `service_monitor.sh` | Every 5 minutes |
| `system_audit.sh` | Every 15 minutes |

### 7. AWS CloudWatch Integration

Installed and configured the Amazon CloudWatch Agent on the EC2 instance.

**CloudWatch Metrics**

The agent collects system performance metrics, including:

- CPU utilization.
- Memory utilization.
- Disk utilization.
- Available inode information.

Metrics are published under the custom namespace:

`LinuxServerMonitoring`

**CloudWatch Logs**

The agent forwards the following log files to CloudWatch:

- `health_check.log`
- `service_monitor.log`
- `system_audit.log`

The logs are organized into the `LinuxServerMonitoring` log group with separate log streams.

### 8. CloudWatch Dashboard

Created a CloudWatch dashboard to visualize server performance, including:

- CPU utilization.
- Memory utilization.
- Disk utilization.

### 9. CloudWatch Alarms and SNS Notifications

Configured CloudWatch Alarms to monitor resource utilization.

| Alarm | Metric | Threshold |
|---|---|---|
| Linux-CPU-High-Usage | CPU idle percentage | 20% or lower |
| Linux-Memory-High-Usage | Memory used percentage | 80% or higher |
| Linux-Disk-High-Usage | Disk used percentage | 80% or higher |

The CPU alarm uses CPU idle percentage, so an idle value of 20% or lower indicates CPU utilization of approximately 80% or higher.

Integrated Amazon SNS with CloudWatch Alarms to send email notifications when an alarm enters the alarm state.

### 10. IAM Security

Created and attached an IAM instance role to the EC2 instance with the `CloudWatchAgentServerPolicy` managed policy.

This allows the CloudWatch Agent to publish monitoring data without storing AWS access keys on the EC2 instance.

## Project Structure

```text
linux-server-monitoring/
│
├── cloudwatch/
│   └── amazon-cloudwatch-agent.json
│
├── docs/
│   └── architecture.md
│
├── logs/
│   ├── health_check.log
│   ├── service_monitor.log
│   └── system_audit.log
│
├── scripts/
│   ├── health_check.sh
│   ├── disk_monitor.sh
│   ├── service_monitor.sh
│   └── system_audit.sh
│
├── .gitignore
└── README.md
```

Log files are generated on the EC2 instance and excluded from Git using `.gitignore`.

## Setup and Execution

### 1. Clone the Repository

```bash
git clone https://github.com/asn453/linux-sever-administration-monitoring.git
cd linux-sever-administration-monitoring
```

### 2. Make the Scripts Executable

```bash
chmod +x scripts/*.sh
```

### 3. Run the Monitoring Scripts

```bash
./scripts/health_check.sh
./scripts/disk_monitor.sh
./scripts/service_monitor.sh
./scripts/system_audit.sh
```

### 4. Configure Cron

Edit the Ubuntu user's crontab:

```bash
crontab -e
```

Add the schedules:

```cron
*/5 * * * * /home/ubuntu/linux-server-monitoring/scripts/health_check.sh
*/5 * * * * /home/ubuntu/linux-server
```

##Project Architecture

```mermaid
flowchart TB
    A["AWS EC2"] --> B["Ubuntu Linux"]
    B --> C["Cron Scheduler"]
    C --> D["Bash Monitoring Scripts"]
    D --> E["Local Log Files"]
    B --> F["CloudWatch Agent"]
    E --> F
    F --> G["CloudWatch Metrics"]
    F --> H["CloudWatch Logs"]
    G --> I["CloudWatch Dashboard"]
    G --> J["CloudWatch Alarms"]
    J --> K["Amazon SNS"]
    K --> L["Email Notifications"]
    M["IAM Instance Role"] -.-> F
