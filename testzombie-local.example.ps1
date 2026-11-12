# Optional local configuration for the TestZombie Windows Example.
# Copy to testzombie-local.ps1, then enter your project credentials.
# The local file is ignored by Git; never commit real credentials.

$env:TZ_API_KEY = ''  # Hier den Projekt-API-Key eintragen
$env:TZ_API_EMAIL = ''  # Hier die E-Mail des Projektzugangs eintragen

# Production default (no configuration necessary): https://testzombie.ai/api
# To use a local development backend, uncomment:
# $env:TZ_API_URL = 'http://localhost/api'

# Optional settings:
# $env:TZ_DISCOVERY_ENABLED = '1'   # Capture UI states and actions
# $env:TZ_CODE_UPDATE = '1'         # Allow safe locator corrections in source files
# $env:TZ_CODE_UPDATE_ROOT = 'C:\MyTests'
# $env:TZ_API_TIMEOUT = '3'
# $env:TZ_API_HEAL_TIMEOUT = '120'

# The included runners already set the WPF app/window identity automatically.
