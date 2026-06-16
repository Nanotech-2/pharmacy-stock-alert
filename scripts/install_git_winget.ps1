Write-Host "Checking for git..."
try {
    $git = & git --version 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Git is already installed: $git"
        exit 0
    }
} catch {
    Write-Host "Git not found. Attempting to install via winget..."
}

# Attempt winget install
if (Get-Command winget -ErrorAction SilentlyContinue) {
    Write-Host "Running: winget install --id Git.Git -e --source winget"
    try {
        winget install --id Git.Git -e --source winget --silent
        if ($LASTEXITCODE -eq 0) {
            Write-Host "winget reported success. Verifying git..."
            & git --version
            exit 0
        } else {
            Write-Host "winget did not complete successfully (exit code $LASTEXITCODE)."
        }
    } catch {
        Write-Host "winget failed: $_"
    }
} else {
    Write-Host "winget not found on this system."
}

Write-Host "Could not install Git automatically. Please install Git from https://git-scm.com/download/win or use Chocolatey: 'choco install git -y' and then re-open PowerShell."