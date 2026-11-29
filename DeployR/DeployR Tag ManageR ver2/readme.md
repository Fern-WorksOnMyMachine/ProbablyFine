<img width="1492" height="957" alt="image" src="https://github.com/user-attachments/assets/ee97a243-3600-4f9e-b186-6ca432f357d1" />


<h1>🏷️ TageR v2</h1>
<h3>DeployR Tag ManageR</h3>
<p><strong>Content tagging, without the chaos. Now with history, direct editing, and portable CSV workflows.</strong></p>
<p>A PowerShell 7 / WPF utility for searching, reviewing, and managing <strong>Content Item tags</strong> in 2Pint DeployR. Built for administrators who would rather manage tags than click through hundreds of Content Items. 😎</p>

<hr>
<h2>⚙️ Requirements &amp; setup</h2>
<ul>
<li>Windows with WPF support.</li>
<li><strong>PowerShell 7</strong>, started in STA mode.</li>
<li>2Pint DeployR with the <code>DeployR.Utility</code> PowerShell module installed.</li>
<li>A valid <strong>DeployR passcode</strong> and sufficient permissions to modify Content Item tags.</li>
<li>Intended for DeployR Enterprise environments; verify compatibility with your deployment.</li>
</ul>
<h3>1. Configure the passcode</h3>
<p>Open <code>TageR.ps1</code> and update the configuration at the beginning of the script:</p>
<pre><code>$DeployRPasscode = 'ChangeMe'</code></pre>
<p><strong>Security:</strong> The passcode is stored in plain text in the script. Never commit a real passcode to GitHub. Keep your configured copy private.</p>
<h3>2. Check the DeployR module path</h3>
<pre><code>$DeployRModule = 'C:\Program Files\2Pint Software\DeployR\Client\PSModules\DeployR.Utility'</code></pre>
<p>Change this path if your DeployR module is installed elsewhere. TageR imports the module and connects to DeployR when launched.</p>
<h3>3. Launch TageR</h3>
<pre><code>pwsh.exe -STA -File "C:\Scripts\TageR.ps1"</code></pre>
<p>The optional <code>TageR.ico</code> can be placed next to the script for the WPF window icon. Because the application runs under <code>pwsh.exe</code>, Windows may still show the PowerShell icon in the taskbar.</p>

<hr>
<h2>🚀 What's new in v2?</h2>
<table>
<thead><tr><th>Feature</th><th>What it adds</th></tr></thead>
<tbody>
<tr><td>✏️ Direct tag editing</td><td>Select a Content Item and click <strong>Edit selected</strong>, or double-click its row. Review and edit the complete tag list, one tag per line.</td></tr>
<tr><td>📜 Change history</td><td>Tag changes are recorded in a local <code>TageR-Changes.csv</code> file beside the script.</td></tr>
<tr><td>🔎 Built-in log viewer</td><td>Search and inspect change history without leaving TageR. The viewer reads the log again every time it opens, with newest entries first.</td></tr>
<tr><td>📥 CSV import</td><td>Restore or synchronize tags from a TageR CSV export, matched by unique Content Item ID.</td></tr>
<tr><td>📤 CSV export</td><td>Export the currently filtered Content Items with their IDs, names, and tags for backup or editing.</td></tr>
<tr><td>🌐 HTML export</td><td>Create a dark-themed, searchable report of the currently filtered Content Items, including tags and status. Suitable for printing or saving as PDF.</td></tr>
<tr><td>📋 Copy tools</td><td>Copy Content Item names, tags, or selected rows using the Copy button, context menu, or Ctrl+C.</td></tr>
<tr><td>🎨 Cleaner interface</td><td>Organized actions, a consolidated Export menu, dark-themed dialogs and log viewer, and less visual clutter.</td></tr>
</tbody></table>

<hr>
<h2>🔍 Search and select</h2>
<ul>
<li>Search Content Item names with implicit contains-matching: <code>EliteBook</code> finds names containing that text.</li>
<li>Filter by existing tags, such as <code>Cache</code> or <code>Verkstad</code>.</li>
<li>Combine both search fields; explicit <code>*</code> and <code>?</code> wildcards are also supported.</li>
<li>Multi-select exact Content Items, or use <strong>Select all</strong> and <strong>Clear selection</strong>.</li>
<li>Use <strong>Reload from DeployR</strong> to refresh the list.</li>
</ul>

<h2>✏️ Three ways to manage tags</h2>
<h3>1. Bulk add / remove</h3>
<ol><li>Search or filter for the relevant Content Items.</li><li>Select the exact rows to change.</li><li>Enter a tag and choose <strong>Preview add</strong> or <strong>Preview remove</strong>.</li><li>Review the affected items and explicitly confirm the changes.</li></ol>
<h3>2. Direct edit</h3>
<ol><li>Select one Content Item and click <strong>Edit selected</strong>, or double-click its row.</li><li>Edit the complete tag list, one tag per line.</li><li>Review the preview showing tags to be added and removed.</li><li>Confirm before anything is written to DeployR.</li></ol>
<h3>3. CSV import</h3>
<ol><li>Use <strong>Export → CSV</strong> to create a backup of the relevant items.</li><li>Edit the exported tag values or keep the file for later restoration.</li><li>Choose <strong>Import CSV</strong> and select the file.</li><li>Review the same safety-style preview used for regular tag changes, then explicitly apply.</li></ol>
<p><strong>⚠️ Important: CSV import synchronizes tags, not just adds them.</strong> For each matching Content Item ID, tags present in the CSV but missing in DeployR are added, and tags currently in DeployR but absent from the CSV are removed. Content Items not included in the CSV are not changed. Read-only items are skipped. Always inspect the preview before confirming.</p>

<hr>
<h2>📜 Change log &amp; history viewer</h2>
<p>v2 writes a local, append-only change history to:</p>
<pre><code>&lt;script folder&gt;\TageR-Changes.csv</code></pre>
<p>The file is created automatically when the first change is logged. It is not a historical import of changes made before logging was introduced.</p>
<p>History entries capture:</p>
<ul><li>Date and time, and the Windows user.</li><li>Content Item name and ID.</li><li>Action type and result, including relevant errors.</li><li>Tags before and after the change.</li></ul>
<p>Logging covers normal tag operations, direct editing, and CSV imports. Click <strong>Change log</strong> to open the read-only viewer. It loads the CSV automatically each time, shows the newest changes first, and supports searching and a detail view with <strong>Added</strong>, <strong>Removed</strong>, <strong>Before</strong>, and <strong>After</strong> tags. Empty detail fields are hidden; error details are shown when available.</p>
<p><strong>Note:</strong> This is a local application log, not a centrally protected audit trail. Keep the CSV if you need the history, and restrict access if tag names or user names are sensitive.</p>

<h2>📤 Export and copy</h2>
<ul>
<li><strong>Export → CSV:</strong> machine-readable snapshot of items matching the current filters; includes IDs for safe re-matching during import.</li>
<li><strong>Export → HTML:</strong> a standalone, dark-themed, searchable report of the current filtered view, with item counts and filter context. It is a report, not an import format.</li>
<li><strong>Copy:</strong> copy selected names, tags, or row details for tickets, documentation, or quick comparisons.</li>
</ul>
<p><strong>Exports respect the active filters.</strong> If you want a complete backup, clear the filters before exporting.</p>

<hr>
<h2>🛡️ Safety first</h2>
<ul>
<li>Changes target <strong>Content Item tags</strong>, not Content Item Version tags.</li>
<li>Selections are tied to specific Content Item IDs rather than relying on visible names alone.</li>
<li>Preview and explicit confirmation are required before writing changes.</li>
<li>Existing tags are preserved during ordinary bulk add/remove operations, except for the tags explicitly being removed.</li>
<li>Read-only items are skipped; changes are checked against DeployR after application.</li>
<li>CSV and HTML exports, copying, and the change log viewer are read-only operations.</li>
</ul>
<p><strong>Recommended first test:</strong> Export a few items to CSV, import the same file without modifications, and confirm the preview reports no changes. Then test a single tag edit and check the Change Log.</p>

<hr>
<h2>🆚 v1 vs v2</h2>
<table><thead><tr><th>Capability</th><th>v1</th><th>v2</th></tr></thead><tbody>
<tr><td>Wildcard Content Item and tag search</td><td>✅</td><td>✅</td></tr>
<tr><td>Multi-selection and bulk add/remove</td><td>✅</td><td>✅</td></tr>
<tr><td>Preview and confirmation</td><td>✅</td><td>✅</td></tr>
<tr><td>Direct edit / double-click</td><td>❌</td><td>✅</td></tr>
<tr><td>CSV backup and restore/sync</td><td>❌</td><td>✅</td></tr>
<tr><td>Searchable HTML report</td><td>❌</td><td>✅</td></tr>
<tr><td>Copy selected data</td><td>❌</td><td>✅</td></tr>
<tr><td>Local change history and viewer</td><td>❌</td><td>✅</td></tr>
<tr><td>Organized toolbar and export menu</td><td>❌</td><td>✅</td></tr>
</tbody></table>

<h2>⚠️ Disclaimer</h2>
<p>TageR is an <strong>unofficial community/hobby project</strong>, not developed, maintained, or officially supported by 2Pint Software. It has been iteratively tested in the author's environment, but has not undergone comprehensive compatibility, security, or production validation. Test on a small set of Content Items and keep a CSV backup before large changes.</p>
<p>Use at your own risk. If it works on your machine too, that's suspiciously good news. 😁</p>
<p><strong>Less clicking. More deploying. ProbablyFine™</strong></p>
