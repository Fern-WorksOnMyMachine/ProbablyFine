<h1 align="center">🏷️ TageR</h1>

<p align="center">
  <b>DeployR Tag ManageR</b><br>
  Content tagging, without the chaos.
</p>

<p align="center">
  A modern PowerShell GUI for searching, managing,
  and bulk-editing Content Item tags in 2Pint DeployR.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/PowerShell-7-blue">
  <img src="https://img.shields.io/badge/Platform-Windows-blue">
  <img src="https://img.shields.io/badge/DeployR-1.4-24517B">
  <img src="https://img.shields.io/badge/Status-Community%20Tool-orange">
</p>

<hr>

<h2>⚙️ Requirements</h2>

Before running TageR, make sure the following requirements
are met.

<ul>
  <li><b>Windows</b> with WPF support.</li>
  <li><b>PowerShell 7</b> installed.</li>
  <li><b>2Pint DeployR</b> with the DeployR.Utility module.</li>
  <li>A valid <b>DeployR Passcode</b>.</li>
  <li>Permission to modify DeployR Content Item metadata.</li>
</ul>

<h3>1. Configure your DeployR Passcode</h3>

TageR connects automatically to DeployR when launched.

Open <code>TageR.ps1</code> and locate the configuration
section at the beginning of the script.

Replace <code>ChangeMe</code> with your DeployR Passcode.

<pre>
$DeployRPasscode = 'ChangeMe'
</pre>

<b>Important:</b> The passcode is stored as plain text
in the script.

Keep your configured script private and never commit
a real passcode to a public repository.

<h3>2. DeployR PowerShell Module</h3>

TageR uses the official <b>DeployR.Utility</b>
PowerShell module.

By default, the script imports the module from:

<pre>
C:\Program Files\2Pint Software\DeployR\Client\PSModules\DeployR.Utility
</pre>

The module path is configured at the beginning
of the script:

<pre>
$DeployRModule = 'C:\Program Files\2Pint Software\DeployR\Client\PSModules\DeployR.Utility'
</pre>

If your module is installed elsewhere, update
this path accordingly.

TageR automatically imports the module and connects
using:

<pre>
Import-Module $DeployRModule
Connect-DeployR -Passcode $DeployRPasscode
</pre>

No manual connection is required.

<h3>3. Launch TageR</h3>

Run the application using PowerShell 7:

<pre>
pwsh.exe -STA -File "C:\Scripts\TageR.ps1"
</pre>

<b>Note:</b> The <code>-STA</code> parameter is required
because TageR uses Windows Presentation Foundation (WPF).

The GUI automatically loads available Content Items
from DeployR after connecting.

<hr>

<h2>🚀 What is TageR?</h2>

TageR is a lightweight PowerShell-based administration
tool designed to make Content Item tag management
in DeployR easier, faster, and safer.

Instead of manually opening individual Content Items
to modify their tags, TageR provides a single interface
for searching, selecting, and updating multiple items.

It is particularly useful when managing large numbers
of Content Items such as:

<ul>
  <li>Driver Packs</li>
  <li>Applications</li>
  <li>Operating System Images</li>
  <li>Scripts</li>
  <li>Other DeployR Content Items</li>
</ul>

TageR focuses exclusively on <b>Content Item metadata</b>.

It does not modify Content Item Versions or Task Sequences.

<hr>

<h2>✨ Features</h2>

<h3>🔎 Smart Content Item Search</h3>

Search Content Items using partial names without
manually adding wildcard characters.

For example:

<pre>
HP
EliteBook
Driver Pack - HP
Windows 11
</pre>

TageR automatically searches for matching text
anywhere in the Content Item name.

Traditional PowerShell wildcards such as
<code>*</code> and <code>?</code> are also supported.

<h3>🏷️ Search by Existing Tags</h3>

Use the separate tag search field to find
Content Items containing a specific tag.

For example:

<pre>
Production
Drivers
Cache
</pre>

Partial tag names are supported.

Both search fields can be combined to narrow
down the results.

For example:

<ul>
  <li><b>Content Item:</b> HP</li>
  <li><b>Tag:</b> Production</li>
</ul>

This displays matching HP Content Items that
also contain a matching Production tag.

<h3>☑️ Multi-Selection</h3>

Select one or multiple Content Items directly
from the results list.

Supported operations include:

<ul>
  <li>Select individual Content Items.</li>
  <li>Select multiple items using Ctrl or Shift.</li>
  <li>Select all currently displayed results.</li>
  <li>Clear the current selection.</li>
</ul>

Only selected Content Items are included
in tag modification operations.

<h3>➕ Add Tags</h3>

Add a new tag to one or multiple Content Items.

Existing tags are preserved.

If a Content Item already contains the requested
tag, TageR skips that item.

<b>Example:</b>

Before:

<pre>
Cache Campus, Drivers
</pre>

Add:

<pre>
Production
</pre>

After:

<pre>
Cache Campus, Drivers, Production
</pre>

<h3>➖ Remove Tags</h3>

Remove a specific tag from selected Content Items.

Only the requested tag is removed.

All other tags remain unchanged.

<b>Example:</b>

Before:

<pre>
Cache Campus, Drivers, Production
</pre>

Remove:

<pre>
Production
</pre>

After:

<pre>
Cache Campus, Drivers
</pre>

<hr>

<h2>🛡️ Safety First</h2>

TageR includes several safeguards to reduce
the risk of accidental metadata changes.

<h3>Preview Before Applying Changes</h3>

Every Add or Remove operation displays a preview
before any changes are written to DeployR.

The preview includes:

<ul>
  <li>The requested operation.</li>
  <li>The tag being added or removed.</li>
  <li>The number of Content Items requiring changes.</li>
  <li>A preview of affected Content Item names.</li>
  <li>The number of skipped or already-correct items.</li>
</ul>

Changes require explicit confirmation.

Click <b>Apply changes</b> to continue,
or <b>Cancel</b> to leave everything unchanged.

<h3>Additional Safeguards</h3>

<ul>
  <li><b>No automatic modifications:</b>
      Searching and selecting items never changes metadata.</li>

  <li><b>Unique ID matching:</b>
      Content Items are updated using their DeployR IDs.</li>

  <li><b>Existing tags preserved:</b>
      Unrelated tags are not intentionally modified.</li>

  <li><b>Duplicate prevention:</b>
      Tags already present are skipped.</li>

  <li><b>Read-only protection:</b>
      Items marked as read-only are skipped.</li>

  <li><b>Fresh metadata:</b>
      Content Item metadata is retrieved again
      before each update.</li>

  <li><b>Post-update verification:</b>
      TageR retrieves the updated metadata to
      verify whether the requested tag change succeeded.</li>

  <li><b>Individual error handling:</b>
      A failed Content Item update does not automatically
      stop the remaining updates.</li>
</ul>

<b>Important:</b> TageR performs live metadata changes
after confirmation.

Preview and verification reduce risk but do not
provide transactional rollback.

Always test changes on a small number of Content Items
before performing large bulk updates.

<hr>

<h2>🖥️ User Interface</h2>

TageR features a custom dark-themed WPF interface.

<ul>
  <li>Modern dark navy appearance.</li>
  <li>Separate Content Item and Tag search fields.</li>
  <li>Multi-selection with persistent highlighting.</li>
  <li>Current tag visibility.</li>
  <li>Dedicated Add and Remove actions.</li>
  <li>Custom confirmation dialogs.</li>
  <li>Operation status and result summaries.</li>
  <li>Manual refresh from DeployR.</li>
</ul>

The interface is designed to keep bulk tag management
simple without sacrificing control over the changes.

<hr>

<h2>📖 How to Use</h2>

<ol>
  <li>Launch <b>TageR.ps1</b> using PowerShell 7.</li>
  <li>Wait for TageR to connect and load Content Items.</li>
  <li>Search by Content Item name, existing tag, or both.</li>
  <li>Select the Content Items you want to modify.</li>
  <li>Enter the tag in the <b>Tag to Manage</b> field.</li>
  <li>Click <b>Preview add</b> or <b>Preview remove</b>.</li>
  <li>Review the proposed changes.</li>
  <li>Click <b>Apply changes</b> to confirm.</li>
  <li>Review the operation results.</li>
</ol>

TageR refreshes Content Item metadata after
the operation completes.

<hr>

<h2>🔧 Technical Details</h2>

TageR is built using:

<ul>
  <li>PowerShell 7</li>
  <li>Windows Presentation Foundation (WPF)</li>
  <li>XAML</li>
  <li>DeployR.Utility PowerShell Module</li>
</ul>

The primary DeployR commands used are:

<pre>
Connect-DeployR
Get-DeployRMetadata
Set-DeployRMetadata
</pre>

TageR operates on:

<pre>
-Type ContentItem
</pre>

<b>Scope:</b> Content Item metadata only.

Content Item Versions are not automatically updated.

<hr>

<h2>⚠️ Disclaimer</h2>

<b>TageR is an unofficial community-developed tool.</b>

It is not developed, maintained, endorsed, or
officially supported by 2Pint Software.

The tool is provided as-is, without warranty.

Test all functionality in your own environment
before using it in production.

The author is not responsible for unintended
metadata changes, configuration issues,
or other problems resulting from its use.

<hr>

<h2>💙 Credits</h2>

Built for DeployR administrators who prefer
spending less time clicking and more time deploying.

<p align="center">
  <b>Less clicking. More deploying. ProbablyFine™</b>
</p>
