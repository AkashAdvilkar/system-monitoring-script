# System Monitoring and Alerting Script

A lightweight Bash script that monitors system disk and memory usage, lists the top 10 resource-consuming processes, logs system health reports, and sends automated email alerts when resource thresholds are crossed.

---

## Features
- **Disk & Memory Monitoring:** Checks root (`/`) disk usage and active RAM usage against customizable thresholds.
- **Process Diagnostics:** Captures the top 10 memory-consuming and top 10 CPU-consuming processes.
- **Automated Logging:** Saves timestamped health reports to `system_monitor.log`.
- **Email Alerting:** Automatically sends an email alert via `mailutils` when disk or memory usage exceeds safe limits.
- **Cron Ready:** Easily scheduled to run automatically in the background.

---

## Prerequisites & Mail Setup (Ubuntu/Debian)

To enable email notifications, you need to install `mailutils` and configure a mail transfer agent (Postfix) to relay emails through an SMTP provider like Gmail.

### 1. Install `mailutils`
Update your package list and install `mailutils`:
```bash
sudo apt update && sudo apt install msmtp msmtp-mta mailutils -y
```
### 2. Configure Gmail SMTP
Create ~/.msmtprc (or /etc/msmtprc for system-wide access) and add your SMTP provider's details 
---bash
defaults
auth           on
tls            on
tls_trust_file /etc/ssl/certs/ca-certificates.crt
logfile        ~/.msmtp.log

account        default
host           smtp.gmail.com
port           587
from           your_email@gmail.com
user           your_email@gmail.com
password       your_16_char_app_password
---

## Installation & Configuration

1. **Clone the repository:**
   ```bash
   git clone https://github.com<your-username>/system-monitoring-script.git
   cd system-monitoring-script
   ```

2. **Configure thresholds and email:**
   Open `system_monitor.sh` and edit the top variables:
   ```bash
   DISK_THRESHOLD=80
   MEM_THRESHOLD=80
   LOG_FILE="system_monitor.log"
   RECIPIENT_EMAIL="your-email@gmail.com"
   ```

3. **Make the script executable:**
   ```bash
   chmod +x system_monitor.sh
   ```

4. **Run the script manually:**
   ```bash
   ./system_monitor.sh
   ```

---

## Automating with Crontab

You can use `cron` to run the monitoring script automatically at regular intervals.

1. **Open your user crontab:**
   ```bash
   crontab -e
   ```

2. **Add a cron job at the bottom of the file:**
   Use the full path to your script so `cron` can locate it and write logs in the proper directory.

   * **Run every 15 minutes:**
     ```cron
     */15 * * * * cd /full/path/to/system-monitoring-script && ./system_monitor.sh
     ```
   * **Run every hour:**
     ```cron
     0 * * * * cd /full/path/to/system-monitoring-script && ./system_monitor.sh
     ```

3. **Save and verify:**
   - In `nano`, press `Ctrl + O`, `Enter` to save, and `Ctrl + X` to exit.
   - Verify your scheduled job is active:
     ```bash
     crontab -l
     ```

---

## Sample Output

```text
============SYSTEM HEALTH CHECK 2026-12-28 20:27:41============

[OK] Disk usage is normal: 68%
[OK] Memory usage is normal: 14%

===Top 10 memory consuming process===
    PID COMMAND         %MEM %CPU
   1097 dockerd          2.7  3.3
    955 snapd            1.3  1.5
   1006 containerd       1.2  1.1
   1024 unattended-upgr  0.9  0.6
    953 networkd-dispat  0.8  0.7
    456 systemd-journal  0.5  0.5
      1 systemd          0.4  7.8
    512 systemd-resolve  0.4  0.2
   1381 systemd          0.3  0.7
    516 systemd-udevd    0.3  0.8

===Top 10 cpu consuming process===
    PID COMMAND         %CPU %MEM
   1458 system_monitor. 14.2  0.1
      1 systemd          7.8  0.4
   1097 dockerd          3.3  2.7
    955 snapd            1.5  1.3
   1417 sshd-session     1.2  0.2
   1006 containerd       1.1  1.2
     12 kworker/u16:0-e  1.1  0.0
    516 systemd-udevd    0.8  0.3
    953 networkd-dispat  0.7  0.8
   1381 systemd          0.7  0.3
====================2026-12-28 20:27:41======================

MAIL SENT SUCCESSFULLY
```
