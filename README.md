PowerShell Log Monitoring Script

Description :

This PowerShell script monitors a CSV log file containing timestamps, job descriptions, status (START/END), and PIDs.



The script:

Calculates the duration of each job.

Marks jobs as:

[OK] if under 5 minutes,

[WARNING] if over 5 minutes,

[ERROR] if over 10 minutes.

Generates a report saved in output_report.log.

Usage
Save your logs in a file named logs.log.

Run the script with:

powershell
.\monitor.ps1
Check the generated report in output_report.log.