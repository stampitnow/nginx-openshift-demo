# 애플리케이션 재빌드 스크립트
# 사용법: .\rebuild-app.ps1

param(
    [string]$AppName = "nginx-app"
)

$ErrorActionPreference = "Stop"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "애플리케이션 재빌드 스크립트" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 현재 위치가 프로젝트 디렉토리인지 확인
if (-not (Test-Path ".\Dockerfile")) {
    Write-Host "✗ 오류: Dockerfile을 찾을 수 없습니다." -ForegroundColor Red
    Write-Host "프로젝트 디렉토리에서 실행해주세요: C:\Users\mih\nginx-openshift-demo" -ForegroundColor Yellow
    exit 1
}

# 로그인 확인
Write-Host "[1/2] OpenShift 로그인 확인 중..." -ForegroundColor Yellow
try {
    $currentUser = oc whoami 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "✗ OpenShift에 로그인되어 있지 않습니다." -ForegroundColor Red
        Write-Host "다음 명령어로 로그인하세요:" -ForegroundColor Yellow
        Write-Host "  oc login -u developer -p developer https://api.crc.testing:6443" -ForegroundColor White
        exit 1
    }
    Write-Host "✓ 로그인 확인: $(oc whoami)" -ForegroundColor Green
} catch {
    Write-Host "✗ 오류: $_" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "[2/2] 재빌드 시작..." -ForegroundColor Yellow
Write-Host "빌드 로그를 확인하세요..." -ForegroundColor Cyan
Write-Host ""

try {
    oc start-build $AppName --from-dir=. --follow
    if ($LASTEXITCODE -ne 0) {
        throw "재빌드에 실패했습니다."
    }
    Write-Host ""
    Write-Host "✓ 재빌드 완료!" -ForegroundColor Green
} catch {
    Write-Host "✗ 오류: $_" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "재빌드 완료!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "새 Pod가 자동으로 배포됩니다..." -ForegroundColor Yellow
Write-Host "Pod 상태를 확인하세요:" -ForegroundColor Cyan
Write-Host "  oc get pods -w" -ForegroundColor White
Write-Host ""

# Pod 상태 확인
Write-Host "현재 Pod 상태:" -ForegroundColor Cyan
oc get pods -l app=$AppName
Write-Host ""

# Route URL 확인
$routeUrl = oc get route $AppName -o jsonpath='{.spec.host}' 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "애플리케이션 URL:" -ForegroundColor Cyan
    Write-Host "  http://$routeUrl" -ForegroundColor Green
    Write-Host ""
    Write-Host "잠시 후 브라우저를 새로고침하여 변경사항을 확인하세요." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "✓ 재빌드 스크립트 실행 완료!" -ForegroundColor Green
