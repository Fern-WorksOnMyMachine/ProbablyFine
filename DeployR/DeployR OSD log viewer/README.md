<img width="1865" height="833" alt="image" src="https://github.com/user-attachments/assets/6978f12e-1ebe-45ab-ab9c-63877fa13c5c" />


> [!IMPORTANT]
> **Credit where credit is due!** The original DeployR metrics parsing logic comes from **Johan Arwidmark** and his excellent [`Get-DeployRMetrics.ps1`](https://github.com/DeploymentResearch/DRFiles/blob/master/Scripts/DeployR/Get-DeployRMetrics.ps1) in the DeploymentResearch/DRFiles repository. This project builds on that foundation with a graphical HTML dashboard, additional troubleshooting views, and a little **Microsoft Copilot love**. 😎
>
> In other words: **Johan did the clever log-parsing work. I gave it some charts, colors, and Copilot-powered polish.**

<div align="center">

# 🔎 DeployR Incident Analyzer PRO

### Turn a DeployR deployment log bundle into an interactive, offline troubleshooting report.

**PowerShell · HTML · Deployment diagnostics · Task sequence analysis**


</div>

> [!NOTE]
> This README describes **v4.3**, the current pilot build. The tool analyzes **one deployment ZIP at a time**. It does not require a database, an online service, or another deployment for comparison.

## Original work & attribution

The underlying metrics parser is based on Johan Arwidmark’s work. See the [original script on GitHub](https://github.com/DeploymentResearch/DRFiles/blob/master/Scripts/DeployR/Get-DeployRMetrics.ps1) for the source and upstream changes. This dashboard is an unofficial visual extension, not an official DeploymentResearch or 2Pint Software product.

## Overview

**DeployR Incident Analyzer PRO** is a Windows PowerShell utility that reads a DeployR deployment log ZIP and generates a self-contained, dark-themed HTML report. It is designed to answer three practical questions:

1. **What happened during this deployment?**
2. **Which errors, warnings, and task sequence steps deserve investigation?**
3. **Where was time spent during installation?**

The report combines task sequence execution details, content transfer statistics, troubleshooting findings, and searchable log evidence into a single browser-based interface. The original log bundle is not modified.

## ✨ Features

| View | What it provides |
|---|---|
| **Overview** | Deployment outcome, duration, errors/warnings, reboot metrics, charts, and key findings. |
| **Errors & Root Cause** | Diagnostic findings, repeated-error grouping, error context, severity filters, and original log evidence. Root-cause suggestions are not presented as proven facts. |
| **Installation Timeline** | Recorded step sequence with relative duration bars and a clickable Step Inspector. |
| **Task Sequence Steps** | All recorded executed steps in **execution order**, with phase, duration, result, search, and filters. |
| **Network & Cache** | Download throughput, retries, content sources, local cache, peer traffic, and transfer statistics. |
| **All Steps** | Searchable and sortable task sequence step table, including preparation and execution times. |
| **Log Explorer** | Search across included log files, filter by source, and inspect original line numbers with paginated results. |
| **Deep Insights** | Repeated-step totals, download-versus-extraction breakdown, log coverage, and reboot summary. |

### 📊 Visual analysis

- Donut charts for **errors vs. warnings**, **content source distribution**, and **execution vs. preparation time**.
- Bar charts for step durations and reported download throughput.
- Clickable step details with script name, exit code, result, start/end times, and matching log evidence.
- An error context viewer with surrounding `DeployR.log` lines.

### 🧠 Evidence-aware diagnostics

- Highlights the **first logged error** separately from the **terminal task sequence failure**.
- Groups repeated diagnostic messages while keeping original events accessible.
- Distinguishes observed events from possible explanations.
- Flags missing supporting logs and questionable timing data.
- Shows a reported failure even when its underlying cause cannot be established from the available evidence.

### 🟡 Recovered connectivity checks

A `PingServer` event containing `Connectivity check failed` is displayed as **WARNING (RECOVERED)** only when:

1. A later `Connectivity check succeeded` or `Internet connectivity confirmed` entry appears in `DeployR.log`, **and**
2. The task sequence completed successfully.

Otherwise, the event remains an error. This is a **reporting classification only**; the original DeployR log entry is preserved. Report counters and charts use the adjusted display severity.

### ⏱ Clock discontinuity handling

If a single clear backward clock jump near a whole-hour offset is detected, the report can display an **estimated corrected deployment duration**. The estimate is labeled, and original timestamps remain unchanged. Ambiguous timing is not silently treated as reliable.

## 📦 Requirements

- **Windows** with Windows PowerShell 5.1 or a compatible PowerShell environment.
- A DeployR deployment **`.zip`** bundle containing `DeployR.log`.
- A browser such as **Microsoft Edge** to open the generated HTML report.
- No external JavaScript libraries or internet connection are needed to view the report.

## 🚀 Getting started

1. Download and extract the release ZIP into a folder.
2. Keep these files together:

   ```text
   New-DeployRAnalyzer.ps1
   Get-DeployRMetrics-Core.ps1
   DeployR-Analyzer-Template.html
   ```

3. Run the analyzer:

   ```powershell
   .\New-DeployRAnalyzer.ps1
   ```

4. Select a deployment ZIP in the file picker. The default folder is:

   ```text
   D:\2Pint Software\DeployR\Logs
   ```

5. The script creates a standalone HTML report **beside the selected ZIP** and opens it in your default browser.

### Command-line usage

```powershell
.\New-DeployRAnalyzer.ps1 -Path 'D:\2Pint Software\DeployR\Logs\example.zip'
```

Create the report without opening it:

```powershell
.\New-DeployRAnalyzer.ps1 -Path 'D:\2Pint Software\DeployR\Logs\example.zip' -NoOpen
```

Specify a custom output location:

```powershell
.\New-DeployRAnalyzer.ps1 -Path 'D:\2Pint Software\DeployR\Logs\example.zip' -OutputPath 'C:\Temp\DeployR-Analysis.html'
```

Adjust the step-duration threshold used for performance findings (in seconds):

```powershell
.\New-DeployRAnalyzer.ps1 -Path 'D:\2Pint Software\DeployR\Logs\example.zip' -SlowStepThresholdSeconds 180
```

> [!IMPORTANT]
> A step exceeding a configurable threshold is **not automatically abnormal**. Its duration is presented for investigation, not as proof of a performance issue.

## ⚙️ How it works

<ol>
<li><strong>Select:</strong> The PowerShell entry point accepts one ZIP bundle.</li>
<li><strong>Parse:</strong> The metrics parser extracts task sequence steps, timings, content acquisitions, warnings, errors, and outcome data from <code>DeployR.log</code>.</li>
<li><strong>Enrich:</strong> The analyzer inspects additional logs and structured download statistics when available.</li>
<li><strong>Analyze:</strong> It derives diagnostic findings, error context, execution metrics, clock-quality indicators, and conditional recovered-connectivity classifications.</li>
<li><strong>Generate:</strong> It embeds report data into a standalone HTML template and saves the finished report.</li>
<li><strong>Explore:</strong> Open the HTML locally, navigate between views, filter records, inspect evidence, and export findings.</li>
</ol>

### Example log sources

| File | Typical analysis |
|---|---|
| `DeployR.log` | Task sequence execution, step results, timestamps, warnings, errors. |
| `DeployR-DownloadStats.json` | Download size, throughput, retries, cache and peer bytes. |
| `DeployR-bootstrap.log` | Bootstrap activity, PowerShell execution, restart-related events. |
| `InjectDrivers.log` | Driver injection and DISM-related diagnostics. |
| `setupact.log` | Windows Setup activity. |
| `setupact_unattendgc.log` | Unattended setup and configuration events. |
| `BGLeader.log` | BranchCache/peer discovery evidence. |
| `DeployR-UI.log`, `DeployR-ProgressUI.log` | UI and progress messages. |
| `TestDeployRConnect.log` | Connectivity test results. |

The report only analyzes files **actually present** in the selected bundle. A missing file is not treated as evidence that no problem occurred.

## 📤 Exports

- **Findings CSV:** Structured diagnostic findings for further review.
- **Troubleshooting summary:** A concise text report with deployment outcome, timing, errors, log coverage, and grouped events.
- **Print / PDF:** Browser print view for sharing or archiving.

## 🔐 Privacy and safety

- Source ZIP and log files are **read-only inputs**; the analyzer does not repair or alter a deployment.
- The HTML report works offline.
- **Treat generated reports as sensitive:** they may contain internal hostnames, server addresses, file paths, computer names, and full log messages.
- Do not publish unredacted deployment reports to public repositories or issue trackers.

## 🧪 Validation status

**Current status: pilot / production candidate, not production-certified.**

JavaScript syntax and simulated UI interactions have been checked against example successful and failed deployment bundles. End-to-end execution in Windows PowerShell and visual/interactive testing in Microsoft Edge, as well as malformed/missing-log and large-ZIP stress testing, remain necessary before production rollout.

## 📁 Project files

| File | Purpose |
|---|---|
| `New-DeployRAnalyzer.ps1` | Main launcher and report generator. |
| `Get-DeployRMetrics-Core.ps1` | DeployR log metrics parser. |
| `DeployR-Analyzer-Template.html` | Offline HTML dashboard template. |
| `README.md` | Project documentation. |

## 💡 Design philosophy

> **One computer. One ZIP. One actionable troubleshooting report.**

The goal is not to generate as many charts as possible. It is to make deployment evidence easier to navigate, keep timing and severity interpretations honest, and reduce the time spent manually reading thousands of log lines.

---

<div align="center">

**Less clicking. More deploying. ProbablyFine™**

</div>
