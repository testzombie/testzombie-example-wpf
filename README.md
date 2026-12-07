# TestZombie AI – WPF Example

Try self-healing and Discovery with a real Windows desktop application. The same native tests run against different versions of the demo UI, without changing their locators.

## Requirements

- Windows with an unlocked desktop session and PowerShell
- Python 3.10+ (64-bit recommended; Python 3.13 recommended for this demo)
- .NET 10 SDK
- A project on [TestZombie AI](https://testzombie.ai)

## Quick start (Python)

Open PowerShell in this repository after cloning or extracting it.

### 1. Install

```powershell
.\setup-uia.ps1
```

This creates a virtual environment and installs the TestZombie Windows package. The runner builds and starts the WPF app for you.

### 2. Connect your project

```powershell
Copy-Item .\testzombie-local.example.ps1 .\testzombie-local.ps1
notepad .\testzombie-local.ps1
```

Enter your project API key and account email. The runners load this file automatically. Do not commit it.

### 3. See self-healing in action

```powershell
.\run-python.ps1 -Level 0
.\run-python.ps1 -Level 1
```

Level 0 establishes the baseline. Level 1 changes the UI locators; TestZombie attempts to heal them automatically. Both runs use the same test and project. The Python runner automatically detects the demo window.

View your runs and healing results in the TestZombie dashboard. The native test is in `tests/python_uiautomation_original.py`.

## Explore further

Try more challenging UI changes after a successful Level 0 run:

```powershell
.\run-python.ps1 -Level 2
.\run-python.ps1 -Level 3
```

### Discovery

```powershell
.\run-python.ps1 -Level 0 -Discovery -CaptureMode CONTENT
.\run-python.ps1 -Level 0 -Discovery -CaptureMode FULL
```

**CONTENT** is the default and collects UI structure and descriptive metadata. **FULL** additionally captures available application contents and values for Discovery. Use only approved test data. The demo uses synthetic data; password values are not intentionally read.

## Using Robot Framework instead?

Choose one adapter, then run Level 0 followed by Level 1 using the same project credentials from step 2.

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

Robot reports are written to `results/`. For a comparison without TestZombie, use `.\run.ps1 -Level 1 -Native` with the corresponding backend.

## Optional: Code Update

Try locator updates safely on a copy of the FlaUI test resources (after FlaUI setup):

```powershell
.\run-codeupdate.ps1 -Level 0 -CodeUpdate -ResetSandbox
.\run-codeupdate.ps1 -Level 1 -CodeUpdate
```

Review the changes in `codeupdate-sandbox/`. Your original sample tests are not modified by this workflow.

## Use TestZombie with your own tests

Install `testzombie-windows` in your existing test environment, set your project credentials and start your native tests using the TestZombie runner. See [the Windows package on PyPI](https://pypi.org/project/testzombie-windows/) for Python and Robot Framework integration commands.

## Help

- For a local wheel instead of PyPI, pass `-LibraryPath 'C:\path\testzombie_windows-0.2.27-py3-none-any.whl'` to the setup script you use.
- If a run cannot heal, check your credentials and project settings, and run Level 0 first in the same project.
- To use explicit window configuration instead of automatic detection, add `-ConfiguredContext` to the Python runner.
- Keep the desktop unlocked. The WPF application needs an interactive Windows session.
- For an existing baseline from an older version, run `.\run-python.ps1 -Level 0 -RefreshMetadata` once.

Visit [testzombie.ai](https://testzombie.ai) to get started.
