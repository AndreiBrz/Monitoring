# monitor.ps1

$logPath = ".\logs.log"
$outputPath = ".\output_report.log"

$jobs = @{} 

# Prepare the output file:
"=== JOB MONITORING REPORT ===`n" | Out-File $outputPath -Encoding utf8

# Read each line from the log file :
Get-Content $logPath | ForEach-Object {
    $parts = $_.Split(',')
    if ($parts.Count -ne 4) { return }

    $timestampStr = $parts[0].Trim()
    $description = $parts[1].Trim()
    $status = $parts[2].Trim().ToUpper()
    $jobId = $parts[3].Trim()

    $timestamp = [datetime]::ParseExact($timestampStr, "HH:mm:ss", $null)

    if ($status -eq "START") {
        $jobs[$jobId] = @{
            Description = $description
            StartTime = $timestamp
        }
    }
    elseif ($status -eq "END" -and $jobs.ContainsKey($jobId)) {
        $job = $jobs[$jobId]
        $duration = $timestamp - $job.StartTime
        $minutes = [math]::Round($duration.TotalMinutes, 2)

        $line = "$($job.Description) (PID: $jobId) ran for $minutes minutes."

        if ($minutes -gt 10) {
            $line = "[ERROR] $line"
        } elseif ($minutes -gt 5) {
            $line = "[WARNING] $line"
        } else {
            $line = "[OK] $line"
        }

        $line | Out-File $outputPath -Append
        $jobs.Remove($jobId)
    }
}

# These jobs are considered incomplete or possibly still running:

if ($jobs.Count -gt 0) {
    "`nUnmatched START jobs (no END found):" | Out-File $outputPath -Append
    foreach ($key in $jobs.Keys) {
        "$($jobs[$key].Description) (PID: $key) started at $($jobs[$key].StartTime.ToString("HH:mm:ss"))" | Out-File $outputPath -Append
    }
}