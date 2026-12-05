# BuildProcessDemo - Automated Deployment Smoke Test
# Verifies that the deployed application responds successfully.

$ErrorActionPreference = "Stop"

$url = "http://127.0.0.1:8095/greet?name=DevOps"
$maxAttempts = 15

Write-Host "Starting deployment smoke test..."
Write-Host "Testing URL: $url"

for ($attempt = 1; $attempt -le $maxAttempts; $attempt++) {

    try {
        $response = Invoke-WebRequest `
            -Uri $url `
            -UseBasicParsing `
            -TimeoutSec 5

        if ($response.StatusCode -ne 200) {
            throw "Unexpected HTTP status: $($response.StatusCode)"
        }

        if ($response.Content -notmatch "DevOps") {
            throw "Response does not contain the expected name."
        }

        Write-Host "Smoke test PASSED!"
        Write-Host "HTTP Status: $($response.StatusCode)"
        Write-Host "Response: $($response.Content)"

        exit 0
    }
    catch {
        Write-Host "Attempt $attempt of $maxAttempts failed."
        Write-Host $_.Exception.Message

        if ($attempt -eq $maxAttempts) {
            Write-Error "Smoke test FAILED."
            exit 1
        }

        Start-Sleep -Seconds 2
    }
}
