# Linux Server Administration, Automation & Monitoring on AWS

## Project Overview

This project demonstrates Linux server administration, Bash automation and cloud-based monitoring using AWS services.

An Ubuntu Linux server hosted on Amazon EC2 is monitored using custom Bash scripts and the Amazon CloudWatch Agent. Scheduled tasks automatically execute health checks, while CloudWatch collects system metrics and log files. CloudWatch Alarms detect abnormal resource utilization and Amazon SNS sends email notifications.

## Architecture

The project uses the following architecture:

- **Amazon EC2:** Hosts the Ubuntu Linux server.
- **Bash:** Automates system health and service monitoring.
- **Cron:** Executes monitoring scripts automatically every five minutes.
- **Amazon CloudWatch Agent:** Collects system metrics and log files.
- **Amazon CloudWatch Metrics:** Monitors CPU, memory, disk and inode-related metrics.
- **Amazon CloudWatch Logs:** Stores monitoring script output.
- **CloudWatch Dashboard:** Visualizes server performance.
- **CloudWatch Alarms:** Detects high CPU, memory and disk utilization.
- **Amazon SNS:** Sends email notifications when alarms enter the configured alarm state.
- **AWS IAM Role:** Grants the EC2 instance permission to publish monitoring data to CloudWatch.

See [Architecture Documentation](docs/architecture.md).

## Technologies Used

| Technology | Purpose |
|---|---|
| Ubuntu Linux | Server operating system |
| AWS EC2 | Cloud-hosted server |
| Bash | Automation scripts |
| Cron | Scheduled execution |
| AWS IAM | Instance permissions |
| CloudWatch Agent | Metrics and log collection |
| CloudWatch Metrics | Performance monitoring |
| CloudWatch Logs | Log management |
| CloudWatch Alarms | Threshold-based alerting |
| Amazon SNS | Email notifications |
| Git & GitHub | Version control and documentation |

## Project Features

### 1. Linux Server Administration

- Process and service management.
- Memory and CPU monitoring.
- Disk and filesystem management.
- User and permission management.
- Linux system troubleshooting.

### 2. Bash Automation

The project contains scripts for automated server monitoring.

**health_check.sh**
- Checks CPU utilization.
- Checks memory utilization.
- Checks disk usage.
- Checks inode usage.
- Evaluates resource utilization against warning and critical thresholds.
- Records monitoring output in a log file.

**service_monitor.sh**
- Checks the status of important Linux services.
- Monitors SSH and Cron services.
- Reports whether services are running.

**disk_monitor.sh**
- Included as a separate disk monitoring script.

### 3. Cron Scheduling

Cron automatically executes the monitoring scripts every five minutes.

Example configuration:

```cron
*/5 * * * * /home/ubuntu/linux-server-monitoring/scripts/health_check.sh
*/5 * * * * /home/ubuntu/linux-server-monitoring/scripts/service_monitor.sh
```

### 4. AWS CloudWatch Metrics

The CloudWatch Agent collects system metrics from the EC2 instance.

Metrics include:
- CPU utilization (idle, user, system, I/O wait and steal).
- Memory utilization.
- Disk utilization.
- Available inode count.

Custom metrics are published under the namespace:

`LinuxServerMonitoring`

### 5. AWS CloudWatch Logs

The CloudWatch Agent collects the following log files:

- `health_check.log`
- `service_monitor.log`

Both log streams are sent to the `LinuxServerMonitoring` CloudWatch Log Group.

### 6. CloudWatch Dashboard and Alarms

A CloudWatch dashboard visualizes server performance.

Three alarms are configured:

| Alarm | Metric | Threshold |
|---|---|---|
| CPU High Usage | CPU idle percentage | Less than or equal to 20% |
| Memory High Usage | Memory used percentage | Greater than or equal to 80% |
| Disk High Usage | Root disk used percentage | Greater than or equal to 80% |

The CPU alarm uses CPU idle percentage, so an idle value of 20% or lower indicates CPU utilization of at least 80%.

### 7. Email Notifications Using SNS

Amazon SNS is integrated with CloudWatch Alarms.

When an alarm enters the ALARM state, SNS sends an email notification to the confirmed email subscription.

## Project Structure

```text
linux-server-monitoring/
│
├── scripts/
│   ├── health_check.sh
│   ├── disk_monitor.sh
│   └── service_monitor.sh
│
├── cloudwatch/
│   └── amazon-cloudwatch-agent.json
│
├── docs/
│   └── architecture.md
│
├── logs/
│
├── .gitignore
└── README.md
```

The `logs/` directory is maintained on the EC2 instance. Generated log files are excluded from Git using `.gitignore`.

## Setup and Configuration

### Prerequisites

- AWS account.
- Ubuntu EC2 instance.
- SSH access to the EC2 instance.
- Git installed.
- IAM role with the `CloudWatchAgentServerPolicy` permissions.

### Step 1: Clone the Repository

```bash
git clone <YOUR_GITHUB_REPOSITORY_URL>
cd linux-server-monitoring
```

### Step 2: Install Required Packages

```bash
sudo apt update

sudo apt install -y \
git curl wget htop tree unzip \
sysstat net-tools dnsutils jq
```

### Step 3: Make Scripts Executable

```bash
chmod +x scripts/*.sh
```

### Step 4: Create the Logs Directory

```bash
mkdir -p logs
```

### Step 5: Configure Cron

Open the Ubuntu user's crontab:

```bash
crontab -e
```

Add:

```cron
*/5 * * * * /home/ubuntu/linux-server-monitoring/scripts/health_check.sh
*/5 * * * * /home/ubuntu/linux-server-monitoring/scripts/service_monitor.sh
```

### Step 6: Configure AWS IAM

Create an IAM role for EC2 and attach the AWS managed policy:

`CloudWatchAgentServerPolicy`

Attach the role to the EC2 instance.

### Step 7: Install CloudWatch Agent

Download and install the appropriate CloudWatch Agent package for your Ubuntu architecture using the official AWS documentation.

### Step 8: Configure CloudWatch Agent

Update:

`cloudwatch/amazon-cloudwatch-agent.json`

Configure the agent to collect CPU, memory, disk metrics and the two monitoring log files.

Validate the configuration:

```bash
python3 -m json.tool cloudwatch/amazon-cloudwatch-agent.json
```

Apply the configuration:

```bash
sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
-a fetch-config \
-m ec2 \
-c file:/home/ubuntu/linux-server-monitoring/cloudwatch/amazon-cloudwatch-agent.json \
-s
```

Check agent status:

```bash
sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -a status
```

## Security Considerations

- Use IAM roles instead of storing AWS access keys on EC2.
- Do not commit private keys, credentials or environment files.
- Exclude generated log files from Git.
- Restrict SSH access through EC2 Security Groups.
- Avoid exposing unnecessary inbound ports.

## Learning Outcomes

Through this project, I gained practical experience in:

- Linux server administration.
- Bash scripting and automation.
- Cron job scheduling.
- Linux resource and service monitoring.
- AWS EC2 and IAM.
- CloudWatch Metrics and Logs.
- CloudWatch dashboards and alarms.
- SNS-based email notifications.
- Git and GitHub version control.

## Future Improvements

- Integrate Prometheus and Grafana for advanced monitoring.
- Add automated recovery actions for selected service failures.
- Introduce infrastructure provisioning using Terraform.
- Integrate CI/CD for automated deployment of monitoring scripts.

## Author

Developed as a practical Linux administration, automation and AWS monitoring project.
