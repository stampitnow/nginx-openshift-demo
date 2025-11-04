# 애플리케이션 정리 스크립트
# 사용법: .\cleanup.ps1

param(
    [string]$ProjectName = "nginx-demo",
    [switch]$DeleteProject = $false
)

$ErrorActionPreference = "Stop"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "애플리케이션 정리 스크립트" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 로그인 확인
Write-Host "[1/1] OpenShift 로그인 확인 중..." -ForegroundColor Yellow
try {
    $currentUser = oc whoami 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "✗ OpenShift에 로그인되어 있지 않습니다." -ForegroundColor Red
        exit 1
    }
    Write-Host "✓ 로그인 확인: $(oc whoami)" -ForegroundColor Green
} catch {
    Write-Host "✗ 오류: $_" -ForegroundColor Red
    exit 1
}

Write-Host ""

# 프로젝트 존재 확인
$projectExists = oc get project $ProjectName 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "프로젝트 '$ProjectName'이(가) 존재하지 않습니다." -ForegroundColor Yellow
    exit 0
}

# 확인 메시지
Write-Host "다음 리소스가 삭제됩니다:" -ForegroundColor Yellow
Write-Host ""
oc get all -n $ProjectName
Write-Host ""

$confirm = Read-Host "정말로 삭제하시겠습니까? (yes/no)"
if ($confirm -ne "yes") {
    Write-Host "취소되었습니다." -ForegroundColor Yellow
    exit 0
}

Write-Host ""

if ($DeleteProject) {
    # 프로젝트 전체 삭제
    Write-Host "프로젝트 '$ProjectName' 전체를 삭제합니다..." -ForegroundColor Yellow
    try {
        oc delete project $ProjectName
        Write-Host "✓ 프로젝트가 삭제되었습니다." -ForegroundColor Green
    } catch {
        Write-Host "✗ 오류: $_" -ForegroundColor Red
        exit 1
    }
} else {
    # app=nginx-app 라벨이 있는 리소스만 삭제
    Write-Host "애플리케이션 리소스를 삭제합니다..." -ForegroundColor Yellow

    try {
        # 프로젝트 전환
        oc project $ProjectName

        # 리소스 삭제
        Write-Host "Deployment, Service, Route 삭제 중..." -ForegroundColor Yellow
        oc delete all -l app=nginx-app 2>&1 | Out-Null

        Write-Host "BuildConfig, ImageStream 삭제 중..." -ForegroundColor Yellow
        oc delete bc/nginx-app 2>&1 | Out-Null
        oc delete is/nginx-app 2>&1 | Out-Null

        Write-Host "ConfigMap 삭제 중 (있는 경우)..." -ForegroundColor Yellow
        oc delete configmap -l app=nginx-app 2>&1 | Out-Null

        Write-Host "✓ 애플리케이션 리소스가 삭제되었습니다." -ForegroundColor Green
    } catch {
        Write-Host "✗ 오류: $_" -ForegroundColor Red
        exit 1
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "정리 완료!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

if (-not $DeleteProject) {
    Write-Host "프로젝트 '$ProjectName'은(는) 유지됩니다." -ForegroundColor Cyan
    Write-Host "프로젝트까지 삭제하려면:" -ForegroundColor Yellow
    Write-Host "  .\cleanup.ps1 -DeleteProject" -ForegroundColor White
    Write-Host "  또는" -ForegroundColor Yellow
    Write-Host "  oc delete project $ProjectName" -ForegroundColor White
}

Write-Host ""
Write-Host "✓ 정리 스크립트 실행 완료!" -ForegroundColor Green
