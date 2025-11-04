# CRC 시작 및 로그인 스크립트
# 사용법: .\start-crc.ps1

$ErrorActionPreference = "Stop"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "CRC 시작 및 로그인 스크립트" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# CRC 상태 확인
Write-Host "[1/4] CRC 상태 확인 중..." -ForegroundColor Yellow
try {
    $status = crc status 2>&1
    if ($status -match "Running") {
        Write-Host "✓ CRC가 이미 실행 중입니다." -ForegroundColor Green
    } else {
        Write-Host "CRC가 실행 중이지 않습니다. 시작합니다..." -ForegroundColor Yellow
        Write-Host ""
        Write-Host "[2/4] CRC 시작 중 (5-10분 소요)..." -ForegroundColor Yellow
        crc start
        if ($LASTEXITCODE -ne 0) {
            throw "CRC 시작에 실패했습니다."
        }
        Write-Host "✓ CRC가 성공적으로 시작되었습니다!" -ForegroundColor Green
    }
} catch {
    Write-Host "✗ 오류: $_" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "[3/4] OpenShift에 로그인 중..." -ForegroundColor Yellow
try {
    oc login -u developer -p developer https://api.crc.testing:6443
    if ($LASTEXITCODE -ne 0) {
        throw "OpenShift 로그인에 실패했습니다."
    }
    Write-Host "✓ 로그인 성공!" -ForegroundColor Green
} catch {
    Write-Host "✗ 오류: $_" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "[4/4] CRC 정보 확인 중..." -ForegroundColor Yellow
Write-Host ""

# 현재 사용자 및 프로젝트 확인
Write-Host "현재 사용자: $(oc whoami)" -ForegroundColor Cyan
Write-Host ""

# CRC 상태 출력
Write-Host "CRC 상태:" -ForegroundColor Cyan
crc status
Write-Host ""

# 웹 콘솔 정보
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "웹 콘솔 접속 정보:" -ForegroundColor Green
Write-Host "  URL: https://console-openshift-console.apps-crc.testing" -ForegroundColor White
Write-Host "  Developer: developer / developer" -ForegroundColor White
Write-Host ""
Write-Host "웹 콘솔을 열려면:" -ForegroundColor Yellow
Write-Host "  crc console" -ForegroundColor White
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 웹 콘솔 열기 옵션
$openConsole = Read-Host "웹 콘솔을 여시겠습니까? (Y/N)"
if ($openConsole -eq "Y" -or $openConsole -eq "y") {
    Write-Host "웹 콘솔을 여는 중..." -ForegroundColor Yellow
    crc console
}

Write-Host ""
Write-Host "✓ 완료! CRC가 준비되었습니다." -ForegroundColor Green
