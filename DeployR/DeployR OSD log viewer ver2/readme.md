<img width="1428" height="590" alt="image" src="https://github.com/user-attachments/assets/1266ce2f-f339-4e34-966c-6f19712a2749" />
<img width="1434" height="463" alt="image" src="https://github.com/user-attachments/assets/49a8d64c-4932-401d-9c0f-843296368652" />



# DeployR Incident Analyzer Community Edition

Independent community troubleshooting tool for 2Pint DeployR. Not affiliated with or supported by 2Pint Software.

## Usage
Keep all three files in the same folder. Run in Windows PowerShell 5.1 or later:

```powershell
.\New-DeployRAnalyzer.ps1 -Path 'C:\Logs\deployment.zip'
```

The generated HTML report contains original log messages, computer names, IP addresses and other potentially sensitive data. **Do not publish generated reports without reviewing and anonymizing them.**

## Network classification
Peer discovery is based on BCMon evidence. Same/cross-subnet classification requires a valid IPv4 client IP and an explicit, unambiguous subnet mask in DeployR.log (e.g. IPSUBNET001, SUBNETMASK001, IPMASK001, IPV4SUBNETMASK, SUBNETMASK, OSDAdapter0SubnetMask or IPSubnet). If unavailable, peers are Unclassified. Peer IP addresses do not establish peer site names.

## Credits and licensing
Metrics parser based on Get-DeployRMetrics.ps1 by Johan Arwidmark, DeploymentResearch/DRFiles, MIT licensed. Preserve the upstream MIT license and copyright notice when redistributing derived code. Review upstream license before public release.

## Validation
Static checks only in this package; real Windows PowerShell and production ZIP integration tests are still required.
