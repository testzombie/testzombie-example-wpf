# TestZombie AI – WPF Example

**Version 0.2.33**

Try self-healing and Discovery with a real Windows desktop application. Run the same tests against different UI versions without changing their locators.

## Requirements

- Windows with an unlocked desktop and PowerShell
- Python 3.10+ (Python 3.13 recommended for the demo)
- .NET 10 SDK
- A project on [TestZombie AI](https://testzombie.ai)

## Quick start

Open a terminal in the extracted or cloned repository. Choose PowerShell or Windows Command Prompt (CMD) and use that same terminal for all three steps.

### 1. Install

Choose your integration. The setup creates or reuses a Python virtual environment and installs TestZombie Windows 0.2.33 or later. The runner builds and starts the WPF app for you.

| Integration | PowerShell | CMD |
| --- | --- | --- |
| Python UIAutomation | `.\setup-uia.ps1` | `powershell -NoProfile -File .\setup-uia.ps1` |
| Robot + FlaUI | `.\setup.ps1` | `powershell -NoProfile -File .\setup.ps1` |
| Robot + RPA.Windows | `.\setup-rpa.ps1` | `powershell -NoProfile -File .\setup-rpa.ps1` |

### 2. Connect your project

**PowerShell**

```powershell
$env:TZ_API_KEY = "<project-api-key>"
$env:TZ_API_EMAIL = "<account-email>"
```

**CMD**

```cmd
set "TZ_API_KEY=<project-api-key>"
set "TZ_API_EMAIL=<account-email>"
```

Replace the placeholders with your credentials. These settings are local to the current terminal. Optionally, copy `testzombie-local.example.ps1` to `testzombie-local.ps1` and enter your credentials there instead. The runners load that file when present, and its settings override the terminal environment. Never commit real credentials.

### 3. See self-healing in action

Run Level 0 first to establish a baseline, then Level 1 with changed UI locators. Use the same project and test framework for both runs.

**Python UIAutomation – PowerShell**

```powershell
.\run-python.ps1 -Level 0
.\run-python.ps1 -Level 1
```

**Python UIAutomation – CMD**

```cmd
powershell -NoProfile -File .\run-python.ps1 -Level 0
powershell -NoProfile -File .\run-python.ps1 -Level 1
```

**Robot Framework + FlaUI – PowerShell**

```powershell
.\run.ps1 -Backend FLAUI -Level 0 -NoDiscovery
.\run.ps1 -Backend FLAUI -Level 1 -NoDiscovery
```

**Robot Framework + FlaUI – CMD**

```cmd
powershell -NoProfile -File .\run.ps1 -Backend FLAUI -Level 0 -NoDiscovery
powershell -NoProfile -File .\run.ps1 -Backend FLAUI -Level 1 -NoDiscovery
```

**Robot Framework + RPA.Windows – PowerShell**

```powershell
.\run.ps1 -Backend RPA -Level 0 -NoDiscovery
.\run.ps1 -Backend RPA -Level 1 -NoDiscovery
```

**Robot Framework + RPA.Windows – CMD**

```cmd
powershell -NoProfile -File .\run.ps1 -Backend RPA -Level 0 -NoDiscovery
powershell -NoProfile -File .\run.ps1 -Backend RPA -Level 1 -NoDiscovery
```

Automatic context detection is available in all three runners. No explicit window filters are needed for the demo when its target is unambiguous. View test runs and healing results in the TestZombie dashboard. A native test may pass even if TestZombie initialization failed; check the startup log.

## Explore further

The following examples use PowerShell. From CMD, prefix each script command with `powershell -NoProfile -File`.

Try more challenging UI changes:

```powershell
.\run-python.ps1 -Level 2
.\run-python.ps1 -Level 3
```

### Discovery

```powershell
.\run-python.ps1 -Level 0 -Discovery -CaptureMode CONTENT
.\run-python.ps1 -Level 0 -Discovery -CaptureMode FULL
```

**CONTENT** (default) collects UI structure and descriptive metadata. **FULL** additionally captures available application contents, input values and control states. Use approved test data; the demo uses synthetic data. Password values are not intentionally read.

To configure Discovery for your own tests, use `TZ_DISCOVERY_ENABLED` and `TZ_CAPTURE_MODE`:

**PowerShell**

```powershell
$env:TZ_DISCOVERY_ENABLED = "1"
$env:TZ_CAPTURE_MODE = "FULL"
```

**CMD**

```cmd
set "TZ_DISCOVERY_ENABLED=1"
set "TZ_CAPTURE_MODE=FULL"
```

Set `TZ_DISCOVERY_ENABLED` to `0` to disable Discovery again. In all three runners, standard mode collects element-level metadata for supported successful lookups rather than full UI snapshots. For Python, ensure your local configuration does not re-enable Discovery after you disable it in the terminal.

### Live Discovery progress (optional)

Enable high-level progress output to see detected controls, snapshot durations, recorded states and upload status while Discovery is running. Works with Python UIAutomation, FlaUI and RPA.Windows in CONTENT and FULL modes.

**PowerShell**

```powershell
$env:TZ_DISCOVERY_VERBOSE = "1"
.\run-python.ps1 -Level 0 -Discovery -CaptureMode CONTENT
```

**CMD**

```cmd
set "TZ_DISCOVERY_VERBOSE=1"
powershell -NoProfile -File .\run-python.ps1 -Level 0 -Discovery -CaptureMode CONTENT
```

For Robot Framework, use the Discovery commands below with the same environment variable. Set `TZ_DISCOVERY_VERBOSE` to `0` to disable live logging. The default is off; it has no effect when Discovery is disabled or initialization fails. Use approved test environments and log destinations: technical AutomationIds may contain confidential information even with best-effort filtering. Console output can add runtime in verbose Discovery mode. If `testzombie-local.ps1` sets the flag, that setting overrides the terminal environment.

### Extended native access

```powershell
.\run-python.ps1 -Level 0 -NativeCoverage
```

Try compound locators, generic controls and direct child access. Add `-Native` for a comparison without TestZombie.

## More Robot Framework examples

Try Levels 2 and 3 using the same `run.ps1` command for your backend. To collect Discovery states and actions:

```powershell
.\run.ps1 -Backend FLAUI -Level 0 -Discovery -CaptureMode CONTENT
.\run.ps1 -Backend RPA -Level 0 -Discovery -CaptureMode CONTENT
```

Replace `CONTENT` with `FULL` to include additional available content. Use `-NoDiscovery` to return to standard mode. For a native comparison, add `-Native` to the corresponding runner command. Reports are written to `results/`.

`-AutoContext` clears explicit application and window filters after loading local configuration. `-ConfiguredContext` supplies demo-specific filters. The RPA runner prefers the shared `.venv` if RPA.Windows is already installed there; use `-PythonExe .\.venv-rpa\Scripts\python.exe` to explicitly select the separate environment if present.

## Optional: Code Update

After FlaUI setup, try locator updates on a copy of the test resources:

```powershell
.\run-codeupdate.ps1 -Level 0 -CodeUpdate -ResetSandbox
.\run-codeupdate.ps1 -Level 1 -CodeUpdate
```

Review changes in `codeupdate-sandbox/`.

## Help

- Library missing or outdated? Run the setup script for your adapter again. For a local wheel, pass `-LibraryPath 'C:\path\testzombie_windows-0.2.33-py3-none-any.whl'` to the setup script.
- API initialization failed? Check your project credentials in the current terminal and any local configuration file. A native test can still pass without TestZombie being active.
- Keep the desktop unlocked and run Level 0 in the same project before trying healing.

For your own tests, see the integration instructions on [PyPI](https://pypi.org/project/testzombie-windows/).

Visit [testzombie.ai](https://testzombie.ai) to get started.
