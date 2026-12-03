<img width="1475" height="890" alt="image" src="https://github.com/user-attachments/assets/19234d9b-9cc2-4a4a-b748-97fa0e957b45" />
<img width="1253" height="840" alt="image" src="https://github.com/user-attachments/assets/dfac0678-87d2-4b30-87a6-74ecc07659ca" />

# TageR | DeployR Tag ManageR

**A PowerShell 7 / WPF utility for managing DeployR Content Item tags, now with version-level tag and status management.**

TageR makes routine tag maintenance easier without editing each item manually in the DeployR console. Browse and filter Content Items, preview tag changes, import and export data, and review a local change history. The new **Manage versions** window extends that workflow to individual Content Item Versions.

> **Release status:** The new version-management functionality is a test build. Its XAML was checked for XML validity, but the WPF UI and write operations have **not yet been validated against a live DeployR server**. Test on non-critical content before using it in production.

## What's new: Version Manager

Select **one Content Item** in the main list and click **Manage versions** to open a dedicated window.

- **Version overview:** View version number, current status, version tags, and unique version ID.
- **Single or bulk editing:** Select one version, or Ctrl/Shift-select multiple versions of the same Content Item.
- **Tag operations:** Keep existing tags, add tags, remove tags, or replace all tags. Enter one tag per line. Replacing with an empty list clears the selected versions' tags.
- **Version status:** Keep the current status or choose **In Development**, **Active**, or **Deprecated**.
- **Combined changes:** Update tags and status together in one operation.
- **Full change preview:** Review each affected version's before/after tags and status before confirming.
- **Change detection:** Reload metadata before writing and skip versions that no longer match the previewed state.
- **Read-back verification:** After each write, retrieve the version again and check its status and tags.
- **Version change history:** View recent changes for the selected Content Item; records are stored separately in `TageR-VersionChanges.csv`.

### Version Manager workflow

1. Launch TageR and select exactly one editable Content Item.
2. Click **Manage versions**.
3. Select one or more versions in the version list.
4. Choose a tag operation and/or target status.
5. Click **Preview changes** to inspect the proposed changes for **every affected version**.
6. Confirm **Apply changes** to write. Cancel leaves the versions unchanged.
7. Review the result summary, refreshed version list, and **Version history**.

**Important:** A bulk update is performed version by version, not as an atomic transaction. If one version fails, other versions may already have been updated. A successful write is reported as verified only after a read-back check. The history also records failed or unverified attempts. This does not constitute rollback support.

## Existing Content Item features

The original Content Item tag workflow remains separate from version-level editing:

- Browse, search, and filter Content Items in a dark-themed WPF interface.
- Edit tags for a selected Content Item.
- Preview proposed changes and explicitly confirm before writing.
- Copy selected results.
- Export filtered results to **CSV** or **HTML**.
- Import Content Item tags from **CSV**, with preview before synchronization.
- Review local Content Item change history through the **Change log** viewer.

**Scope distinction:** Editing tags on a Content Item does **not** automatically update the tags on its versions, and editing a version does **not** automatically update the parent Content Item tags.

## Requirements

- Windows with **PowerShell 7**.
- A WPF-capable interactive desktop session.
- Access to a compatible DeployR server.
- The **DeployR.Utility** PowerShell module.
- Appropriate permissions to read and modify DeployR metadata.

The script currently expects the module at:

```powershell
C:\Program Files\2Pint Software\DeployR\Client\PSModules\DeployR.Utility
```

Adjust the path in the configuration section if your installation differs.

## Configuration and launch

1. Save `TageR.ps1` locally, optionally with `TageR.ico` in the same directory for the custom window icon.
2. Open the script and configure:

   ```powershell
   $DeployRModule = 'C:\Program Files\2Pint Software\DeployR\Client\PSModules\DeployR.Utility'
   $DeployRPasscode = 'ChangeMe'
   ```

3. Run it in PowerShell 7 with STA enabled:

   ```powershell
   pwsh.exe -NoProfile -STA -File "C:\Tools\TageR.ps1"
   ```

The script imports `DeployR.Utility` and calls `Connect-DeployR` before opening the interface. If the connection fails, the UI does not launch.

> **Security note:** The current script stores its configured passcode in a PowerShell variable in the script file. Do not commit a real passcode to GitHub. Restrict access to local copies containing credentials.

## Change history

| Area | History | Purpose |
|---|---|---|
| Content Item tags | Existing local CSV history and **Change log** viewer | Records Content Item tag changes |
| Content Item Versions | `TageR-VersionChanges.csv` and **Version history** | Records version tag/status changes, outcomes, and verification failures |

Version history includes timestamp, Windows user, parent Content Item ID/name, version number/ID, before/after status and tags, result, and details. The separate file avoids changing the existing Content Item log schema.

History is **local to the machine/folder where TageR runs**, not a centralized DeployR audit log.

## Safety and limitations

- **No automatic writes:** Version changes require an explicit preview and confirmation.
- **Read-only items:** The Version Manager refuses a parent Content Item marked read-only.
- **Concurrent changes:** Before saving each version, TageR compares current values and last-modified metadata with the preview snapshot; changed versions are skipped.
- **No rollback:** Partial success is possible in bulk operations.
- **No cross-item bulk version editing:** You can select multiple versions **within one Content Item**. The main window must have exactly one parent item selected.
- **Status changes matter:** Activating or deprecating a version may affect downstream deployment workflows. Verify intended behavior in your DeployR environment.
- **Test build:** PowerShell/WPF runtime behavior, module compatibility, and status writes still require live-server validation.

### Recommended first test

Use a disposable Content Item with at least two versions:

1. Open **Manage versions** and confirm the displayed tags/status match the DeployR console.
2. Add a harmless tag to one version; preview, apply, and verify in DeployR.
3. Remove that tag and verify the other version is untouched.
4. Test a status change on a disposable version and verify its actual server-side status.
5. Select two versions, preview a bulk tag change, and confirm the per-version results and history.
6. Check that existing Content Item editing, CSV import/export, and Change log still behave as before.

## Technical notes

Version metadata is read using `Get-DeployRMetadata -Type ContentItemVersion` with the parent Content Item ID and version number, and written using `Set-DeployRMetadata -Type ContentItemVersion`. The implementation modifies the `tags` and `status` properties of each retrieved version object and verifies them with a subsequent read.

For DeployR product behavior and supported metadata, refer to the [official 2Pint DeployR documentation](https://documentation.2pintsoftware.com/deployr).

## Changelog

### Version Manager update (test build)

**Added**
- Separate **Manage versions** window.
- Per-version tag editing and version status selection.
- Multi-selection and bulk operations within a Content Item.
- Detailed before/after preview and explicit confirmation.
- Per-version concurrency checks and read-back verification.
- Separate version change history and results summary.

**Preserved**
- Existing parent Content Item tag workflow.
- Search/filter, copy, CSV/HTML export, CSV import, and original change log.

**Not yet verified**
- End-to-end execution in Windows WPF.
- Real DeployR server writes, including status changes.
- Regression testing of all existing UI interactions.

---

**TageR is an independent community utility, not an official 2Pint Software product.**

*Less clicking. More deploying. ProbablyFine™*
