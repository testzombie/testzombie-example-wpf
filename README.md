# TestZombie AI – WPF Example

Try self-healing and Discovery with a real Windows desktop application. Run the same tests against different UI versions without changing their locators.

## Requirements

- Windows with an unlocked desktop and PowerShell
- Python 3.10+ (Python 3.13 recommended for the demo)
- .NET 10 SDK
- A project on [TestZombie AI](https://testzombie.ai)

## Quick start (Python)

Open a terminal in the extracted or cloned repository. Choose PowerShell or Windows Command Prompt (CMD) and use that same terminal for all three steps.

### 1. Install

**PowerShell**

```powershell
.\setup-uia.ps1
```

**CMD**

```cmd
powershell -NoProfile -File .\setup-uia.ps1
```

The setup creates a Python virtual environment and installs TestZombie Windows 0.2.30 or later. The runner builds and starts the WPF app for you.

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

**PowerShell**

```powershell
.\run-python.ps1 -Level 0
.\run-python.ps1 -Level 1
```

**CMD**

```cmd
powershell -NoProfile -File .\run-python.ps1 -Level 0
powershell -NoProfile -File .\run-python.ps1 -Level 1
```

Level 0 establishes the baseline. Level 1 changes the UI locators; TestZombie attempts to heal them automatically. Both runs use the same test and project. The Python runner automatically detects the demo window.

View your runs and healing results in the TestZombie dashboard. The native test is in `tests/python_uiautomation_original.py`.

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

Set `TZ_DISCOVERY_ENABLED` to `0` to disable Discovery again. The standard native Python mode collects element-level metadata rather than full UI snapshots on successful lookups.

### Extended native access

```powershell
.\run-python.ps1 -Level 0 -NativeCoverage
```

Try compound locators, generic controls and direct child access. Add `-Native` for a comparison without TestZombie.

## Robot Framework

Use the same project credentials from step 2.

**FlaUILibrary**

```powershell
.\setup.ps1
.\run.ps1 -Level 0
.\run.ps1 -Level 1
```

**RPA.Windows**

```powershell
.\setup-rpa.ps1
.\run.ps1 -Backend RPA -Level 0
.\run.ps1 -Backend RPA -Level 1
```

Robot reports are written to `results/`. Add `-Native` to compare with a run without TestZombie.

## Optional: Code Update

After FlaUI setup, try locator updates on a copy of the test resources:

```powershell
.\run-codeupdate.ps1 -Level 0 -CodeUpdate -ResetSandbox
.\run-codeupdate.ps1 -Level 1 -CodeUpdate
```

Review changes in `codeupdate-sandbox/`.

## Help

- Library missing or outdated? Run the setup script for your adapter again. For a local wheel, pass `-LibraryPath 'C:\path\testzombie_windows-0.2.30-py3-none-any.whl'` to the setup script.
- API initialization failed? Check your project credentials in the current terminal and any local configuration file. A native test can still pass without TestZombie being active.
- Keep the desktop unlocked and run Level 0 in the same project before trying healing.

For your own tests, see the integration instructions on [PyPI](https://pypi.org/project/testzombie-windows/).

Visit [testzombie.ai](https://testzombie.ai) to get started.
