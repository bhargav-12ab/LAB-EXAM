# Blockchain Transaction Viewer - Setup Script
# For Windows PowerShell

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "  Blockchain Transaction Viewer Setup   " -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""

# Check Node.js
Write-Host "Checking Node.js installation..." -ForegroundColor Yellow
try {
    $nodeVersion = node --version
    Write-Host "✓ Node.js found: $nodeVersion" -ForegroundColor Green
    
    # Check version
    $versionNumber = [int]($nodeVersion -replace 'v(\d+)\..*', '$1')
    if ($versionNumber -lt 18) {
        Write-Host "⚠ Warning: Node.js 18 or higher recommended" -ForegroundColor Yellow
    }
} catch {
    Write-Host "✗ Node.js not found. Please install Node.js 18+ from https://nodejs.org" -ForegroundColor Red
    exit 1
}

# Check npm
Write-Host "Checking npm installation..." -ForegroundColor Yellow
try {
    $npmVersion = npm --version
    Write-Host "✓ npm found: v$npmVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ npm not found" -ForegroundColor Red
    exit 1
}

# Check Redis
Write-Host "Checking Redis installation..." -ForegroundColor Yellow
try {
    $redisVersion = redis-server --version
    Write-Host "✓ Redis found" -ForegroundColor Green
} catch {
    Write-Host "⚠ Redis not found. You can install it or use Docker" -ForegroundColor Yellow
    Write-Host "  Option 1: Install from https://redis.io/download" -ForegroundColor Gray
    Write-Host "  Option 2: Use Docker: docker run -d -p 6379:6379 redis:7-alpine" -ForegroundColor Gray
}

Write-Host ""
Write-Host "Installing dependencies..." -ForegroundColor Yellow
npm install

if ($LASTEXITCODE -ne 0) {
    Write-Host "✗ npm install failed" -ForegroundColor Red
    exit 1
}
Write-Host "✓ Dependencies installed" -ForegroundColor Green

Write-Host ""
Write-Host "Setting up environment..." -ForegroundColor Yellow

if (Test-Path ".env") {
    Write-Host "⚠ .env file already exists. Skipping..." -ForegroundColor Yellow
} else {
    Copy-Item ".env.example" ".env"
    Write-Host "✓ Created .env file from template" -ForegroundColor Green
    Write-Host ""
    Write-Host "⚠ IMPORTANT: Edit .env file and add your Web3 provider URL" -ForegroundColor Yellow
    Write-Host "  Get a free API key from:" -ForegroundColor Gray
    Write-Host "  - Infura: https://infura.io" -ForegroundColor Gray
    Write-Host "  - Alchemy: https://alchemy.com" -ForegroundColor Gray
}

Write-Host ""
Write-Host "Creating directories..." -ForegroundColor Yellow
New-Item -ItemType Directory -Force -Path "logs" | Out-Null
New-Item -ItemType Directory -Force -Path "data" | Out-Null
Write-Host "✓ Directories created" -ForegroundColor Green

Write-Host ""
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "  Setup Complete!                       " -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. Edit .env file with your configuration:" -ForegroundColor White
Write-Host "   notepad .env" -ForegroundColor Gray
Write-Host ""
Write-Host "2. Start Redis (if not running):" -ForegroundColor White
Write-Host "   redis-server" -ForegroundColor Gray
Write-Host "   OR" -ForegroundColor Gray
Write-Host "   docker run -d -p 6379:6379 redis:7-alpine" -ForegroundColor Gray
Write-Host ""
Write-Host "3. Generate an API key:" -ForegroundColor White
Write-Host "   npm run generate-key" -ForegroundColor Gray
Write-Host ""
Write-Host "4. Start the application:" -ForegroundColor White
Write-Host "   npm start" -ForegroundColor Gray
Write-Host "   OR for development:" -ForegroundColor Gray
Write-Host "   npm run dev" -ForegroundColor Gray
Write-Host ""
Write-Host "5. Open in browser:" -ForegroundColor White
Write-Host "   http://localhost:3000" -ForegroundColor Gray
Write-Host ""
Write-Host "For detailed instructions, see README.md" -ForegroundColor Cyan
Write-Host ""
