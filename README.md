# TestZombie AI – Windows Example

Dieses eigenständige Beispiel zeigt, wie **Self-Healing**, **Code Update** und **Discovery** mit bestehenden Windows-UI-Tests funktionieren. Die Tests nutzen unveränderte native Aufrufe von **FlaUILibrary**, **RPA.Windows** oder **Python `uiautomation`**. Es sind keine TestZombie-Keywords im Kundentest erforderlich.

Die TestZombie Windows Library ist **nicht** enthalten und wird separat mit `pip` installiert.

## Voraussetzungen

- Windows mit interaktiver, entsperrter Desktop-Sitzung
- **.NET 10 SDK** zum Bauen der WPF-Demo
- **64-Bit CPython 3.10–3.14** und PowerShell
- TestZombie-Projekt mit API-Key und E-Mail für Healing, Discovery und Code Update

## 1. Installation

ZIP entpacken und PowerShell im Ordner `TestZombie-Windows-Example` öffnen.

**Empfohlen – Library über pip installieren:**

```powershell
.\setup.ps1
```

Das Setup richtet `.venv` ein, installiert die benötigten FlaUI-/Robot-Abhängigkeiten sowie `testzombie-windows` aus dem konfigurierten Paketindex und baut die WPF-App.

**Alternative – Installation aus einer lokalen Wheel-Datei:**

```powershell
.\setup.ps1 -LibraryPath 'C:\Pakete\testzombie_windows-0.2.25-py3-none-any.whl'
```

Ebenso möglich ist `-LibraryPath 'C:\Quellcode\testzombie-windows'` mit einer `pyproject.toml` im Verzeichnis. Die Library muss nicht neben dem Example liegen. Der Aufruf `-UpgradeLibrary` aktualisiert eine vorhandene pip-Installation ausdrücklich; Demo-Runner installieren oder aktualisieren keine Pakete automatisch.

**Manuelle Installation in einer vorhandenen Python-Umgebung:**

```powershell
python -m pip install 'testzombie-windows[flaui]'
# oder: python -m pip install 'C:\Pakete\testzombie_windows-0.2.25-py3-none-any.whl'
python -m pip show testzombie-windows
```

Die Library, Robot Framework und der jeweilige native Adapter müssen in **derselben Python-Umgebung** installiert sein. Das Setup benötigt mindestens Library **v0.2.25**.

## 2. Projekt verbinden

```powershell
Copy-Item .\testzombie-local.example.ps1 .\testzombie-local.ps1
notepad .\testzombie-local.ps1
```

In der lokalen Datei `TZ_API_KEY` und `TZ_API_EMAIL` mit deinen Projektwerten ausfüllen. Die Runner laden diese Datei automatisch. Sie ist in `.gitignore` ausgeschlossen; bitte keine Zugangsdaten weitergeben oder committen.

Die Library verwendet standardmäßig **`https://testzombie.ai/api`**. Für die Produktivumgebung muss `TZ_API_URL` nicht gesetzt werden. Für eine eigene Dev-Installation kann die URL optional überschrieben werden:

```powershell
$env:TZ_API_URL = 'http://localhost/api'
```

Die Runner konfigurieren `TZ_APP_NAME`, `TZ_WINDOW_NAME` und `TZ_WINDOW_AUTOMATION_ID` passend zur mitgelieferten WPF-Demo. Weitere Konfigurationsvariablen sind in der README des separat installierbaren Library-Pakets beschrieben.

## 3. Self-Healing ausprobieren (FlaUI)

```powershell
# Originalzustand: native Locatoren funktionieren
.\run.ps1 -Level 0

# Geänderte UI: dieselben Tests und Locatoren, Self-Healing wird benötigt
.\run.ps1 -Level 1
```

Die WPF-App simuliert über `-Level 0..3` Änderungen an AutomationIds und UI-Verhalten. Der Testcode bleibt dabei unverändert. Für Healing zunächst **Level 0 als Baseline** im selben TestZombie-Projekt ausführen. Nach dem Lauf liegen Robot-Reports unter `results/`.

Vergleich ohne TestZombie:

```powershell
.\run.ps1 -Level 1 -Native
```

## 4. Code Update ausprobieren (FlaUI)

Dieser Ablauf zeigt den bestätigten Anwendungsfall mit **nativen Keywords in mehrfach importierten `.resource`-Dateien**. Code Update arbeitet ausschließlich auf einer Kopie im `codeupdate-sandbox/`-Ordner und verändert nicht die Originaltests.

```powershell
# 1. Baseline erzeugen und die isolierte Kopie zurücksetzen
.\run-codeupdate.ps1 -Backend FLAUI -Level 0 -CodeUpdate -ResetSandbox

# 2. Healing findet neue Locatoren und aktualisiert die kopierte .resource-Datei
.\run-codeupdate.ps1 -Backend FLAUI -Level 1 -CodeUpdate

# 3. Erneuter Lauf: korrigierter Locator funktioniert direkt
.\run-codeupdate.ps1 -Backend FLAUI -Level 1 -CodeUpdate
```

Bei einer Quellcodeänderung erzeugt die Library eine `.testzombie.bak`-Sicherung. Code Update ist ansonsten standardmäßig **deaktiviert** (`TZ_CODE_UPDATE=0`). Vor der Aktivierung in echten Kundenprojekten Änderungen über Versionskontrolle absichern und mit `TZ_CODE_UPDATE_ROOT` auf das erlaubte Quellverzeichnis begrenzen.

## 5. Discovery und weitere Adapter

**Discovery im WPF Control Lab:**

```powershell
.\run-control-lab.ps1 -Level 0 -Extended -Discovery
```

Dies demonstriert UIA-Controls einschließlich DatePicker. Die `TZ UIA ...`-Keywords in diesem **optionalen Control Lab** dienen nur zur gezielten Demonstration; sie sind für die transparente Integration bestehender Kundentests nicht erforderlich.

**Robot Framework + RPA.Windows:**

```powershell
.\setup-rpa.ps1
.\run.ps1 -Backend RPA -Level 0
.\run.ps1 -Backend RPA -Level 1
```

**Direkte Python-Tests mit `uiautomation`:**

```powershell
.\setup-uia.ps1
.\run-python.ps1 -Level 0
.\run-python.ps1 -Level 1 -Discovery
```

Die Python-Testdatei `tests/python_uiautomation_original.py` verwendet ausschließlich native `uiautomation`-Aufrufe. TestZombie wird beim Start über den Runner aktiviert, ohne die Testdatei zu ändern.

Wenn die Library noch nicht auf deinem Python-Paketindex verfügbar ist, kann auch bei `setup-rpa.ps1` oder `setup-uia.ps1` der Parameter `-LibraryPath 'C:\Pakete\testzombie_windows-0.2.25-py3-none-any.whl'` verwendet werden.

**WPF-Anwendung ohne API oder Library anzeigen:**

```powershell
.\run-control-lab.ps1 -ShowOnly
```

## Eigene Tests ohne Codeänderung anbinden

Auch außerhalb dieser Demo müssen bestehende Testdateien keine TestZombie-Aufrufe enthalten. Die Integration erfolgt über den Startbefehl mit dem Python-Interpreter, in dem die Library und der native Adapter installiert sind.

```powershell
# In deiner Testumgebung: Credentials und Anwendungsfenster konfigurieren
$env:TZ_API_KEY = '<PROJEKT_API_KEY>'
$env:TZ_API_EMAIL = '<ACCOUNT_EMAIL>'
$env:TZ_APP_NAME = 'MeineAnwendung'
$env:TZ_WINDOW_NAME = 'Hauptfenster'

# Native FlaUI/Robot-Suite unverändert ausführen
python -m testzombie_windows.run_robot --backend FLAUI -- 'C:\Tests\suite.robot'

# Oder bestehendes Python-uiautomation-Skript unverändert ausführen
python -m testzombie_windows.run_python 'C:\Tests\meine_tests.py'
```

Für Robot Framework mit RPA.Windows stattdessen `--backend RPA_WINDOWS` verwenden. Installation und Konfiguration jeweils in **der tatsächlich verwendeten Python-Umgebung** vornehmen. `TZ_CODE_UPDATE` bleibt dabei standardmäßig deaktiviert.

## Konfiguration und Hilfe

| Option | Zweck |
| --- | --- |
| `TZ_API_KEY`, `TZ_API_EMAIL` | Projekt-Zugangsdaten (für Healing/Discovery erforderlich) |
| `TZ_API_URL` | Optionaler API-Override; Default `https://testzombie.ai/api` |
| `TZ_DISCOVERY_ENABLED=1` | UI-Zustände und Testaktionen erfassen |
| `TZ_CODE_UPDATE=1` | Automatische Korrektur eindeutiger Locator-Referenzen erlauben |
| `TZ_CODE_UPDATE_ROOT` | Schreibbereich für Code Update begrenzen |
| `TZ_API_TIMEOUT`, `TZ_API_HEAL_TIMEOUT` | Request-Timeouts bei Bedarf anpassen |

- **Library nicht gefunden:** Die installierte Umgebung mit `.\.venv\Scripts\python.exe -m pip show testzombie-windows` überprüfen oder `setup.ps1` erneut ausführen. Separate `.venv-rpa`/`.venv-uia` erfordern eine eigene Library-Installation.
- **Keine Healing-Ergebnisse:** Zugangsdaten und Serververbindung prüfen; Level 0 vor Level 1 im gleichen Projekt ausführen.
- **Kein sichtbares Fenster:** Nur in einer interaktiven Windows-Desktop-Sitzung ausführen; `.NET 10 SDK` muss installiert sein.
- **Ergebnisse:** `results/.../log.html` und `report.html` öffnen. Logs vor dem Weitergeben auf sensible Daten prüfen.

Das Example enthält ausschließlich die WPF-Demo, native Testbeispiele, benötigte Runner und die lokale Konfigurationsvorlage – **keine Library-Dateien, keine Discovery-Payloads und keine Entwicklungs-History**.
