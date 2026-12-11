# Copy to testzombie-local.ps1 and enter your project credentials.
# Never commit the local file or real credentials.
$env:TZ_API_KEY = ''
$env:TZ_API_EMAIL = ''

# Optional: use a custom API endpoint (default: https://testzombie.ai/api).
# $env:TZ_API_URL = 'https://your-server/api'

# Optional: additional Discovery content (approved test data only).
# $env:TZ_DISCOVERY_ENABLED = '1'
# $env:TZ_CAPTURE_MODE = 'FULL'

# Optional: live console progress while Discovery is enabled (default: off).
# $env:TZ_DISCOVERY_VERBOSE = '1'
