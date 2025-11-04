# Nginx 애플리케이션 배포 스크립트
# 사용법: .\deploy-app.ps1

param(
    [string]$ProjectName = "nginx-demo",
    [string]$AppName = "nginx-app"
)

$ErrorActionPreference = "Stop"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Nginx 애플리케이션 배포 스크립트" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 현재 위치가 프로젝트 디렉토리인지 확인
$currentDir = Get-Location
if (-not (Test-Path ".\Dockerfile")) {
    Write-Host "✗ 오류: Dockerfile을 찾을 수 없습니다." -ForegroundColor Red
    Write-Host "프로젝트 디렉토리에서 실행해주세요: C:\Users\mih\nginx-openshift-demo" -ForegroundColor Yellow
    exit 1
}

# 로그인 확인
Write-Host "[1/6] OpenShift 로그인 확인 중..." -ForegroundColor Yellow
try {
    $currentUser = oc whoami 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "OpenShift에 로그인되어 있지 않습니다." -ForegroundColor Yellow
        Write-Host "로그인을 시도합니다..." -ForegroundColor Yellow
        oc login -u developer -p developer https://api.crc.testing:6443
    }
    Write-Host "✓ 로그인 확인: $(oc whoami)" -ForegroundColor Green
} catch {
    Write-Host "✗ 오류: OpenShift 로그인에 실패했습니다." -ForegroundColor Red
    Write-Host "먼저 'crc start' 명령어로 CRC를 시작해주세요." -ForegroundColor Yellow
    exit 1
}

Write-Host ""
Write-Host "[2/6] 프로젝트 생성/확인 중..." -ForegroundColor Yellow
try {
    # 프로젝트 존재 여부 확인
    $projectExists = oc get project $ProjectName 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "프로젝트 '$ProjectName'를 생성합니다..." -ForegroundColor Yellow
        oc new-project $ProjectName
    } else {
        Write-Host "프로젝트 '$ProjectName'가 이미 존재합니다. 사용합니다." -ForegroundColor Yellow
        oc project $ProjectName
    }
    Write-Host "✓ 프로젝트: $ProjectName" -ForegroundColor Green
} catch {
    Write-Host "✗ 오류: $_" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "[3/6] BuildConfig 생성 중..." -ForegroundColor Yellow
try {
    # BuildConfig 존재 여부 확인
    $bcExists = oc get bc $AppName 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "BuildConfig를 생성합니다..." -ForegroundColor Yellow
        oc new-build --name=$AppName --binary --strategy=docker
        if ($LASTEXITCODE -ne 0) {
            throw "BuildConfig 생성에 실패했습니다."
        }
    } else {
        Write-Host "BuildConfig가 이미 존재합니다." -ForegroundColor Yellow
    }
    Write-Host "✓ BuildConfig 준비 완료" -ForegroundColor Green
} catch {
    Write-Host "✗ 오류: $_" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "[4/6] 애플리케이션 빌드 중..." -ForegroundColor Yellow
Write-Host "빌드 시간: 약 2-5분 소요" -ForegroundColor Cyan
Write-Host ""
try {
    oc start-build $AppName --from-dir=. --follow
    if ($LASTEXITCODE -ne 0) {
        throw "빌드에 실패했습니다."
    }
    Write-Host ""
    Write-Host "✓ 빌드 완료!" -ForegroundColor Green
} catch {
    Write-Host "✗ 오류: $_" -ForegroundColor Red
    Write-Host ""
    Write-Host "빌드 로그를 확인하세요:" -ForegroundColor Yellow
    Write-Host "  oc logs -f bc/$AppName" -ForegroundColor White
    exit 1
}

Write-Host ""
Write-Host "[5/6] Deployment 및 Service 생성 중..." -ForegroundColor Yellow
try {
    # Deployment 존재 여부 확인
    $deployExists = oc get deployment $AppName 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Deployment를 생성합니다..." -ForegroundColor Yellow
        oc new-app $AppName --name=$AppName
        if ($LASTEXITCODE -ne 0) {
            throw "Deployment 생성에 실패했습니다."
        }

        # Pod가 Ready 상태가 될 때까지 대기
        Write-Host "Pod가 시작될 때까지 대기 중..." -ForegroundColor Yellow
        $timeout = 120
        $elapsed = 0
        while ($elapsed -lt $timeout) {
            $podStatus = oc get pods -l app=$AppName -o jsonpath='{.items[0].status.phase}' 2>&1
            if ($podStatus -eq "Running") {
                Write-Host "✓ Pod가 실행 중입니다!" -ForegroundColor Green
                break
            }
            Start-Sleep -Seconds 5
            $elapsed += 5
            Write-Host "." -NoNewline
        }
        Write-Host ""
    } else {
        Write-Host "Deployment가 이미 존재합니다." -ForegroundColor Yellow
    }
    Write-Host "✓ Deployment 및 Service 준비 완료" -ForegroundColor Green
} catch {
    Write-Host "✗ 오류: $_" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "[6/6] Route 생성 중..." -ForegroundColor Yellow
try {
    # Route 존재 여부 확인
    $routeExists = oc get route $AppName 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Route를 생성합니다..." -ForegroundColor Yellow
        oc expose service $AppName
        if ($LASTEXITCODE -ne 0) {
            throw "Route 생성에 실패했습니다."
        }
    } else {
        Write-Host "Route가 이미 존재합니다." -ForegroundColor Yellow
    }
    Write-Host "✓ Route 생성 완료" -ForegroundColor Green
} catch {
    Write-Host "✗ 오류: $_" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "배포 완료!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 배포 정보 출력
Write-Host "배포 정보:" -ForegroundColor Cyan
Write-Host "  프로젝트: $ProjectName" -ForegroundColor White
Write-Host "  애플리케이션: $AppName" -ForegroundColor White
Write-Host ""

# Route URL 확인
$routeUrl = oc get route $AppName -o jsonpath='{.spec.host}'
Write-Host "애플리케이션 URL:" -ForegroundColor Cyan
Write-Host "  http://$routeUrl" -ForegroundColor Green
Write-Host ""

# 리소스 상태 출력
Write-Host "리소스 상태:" -ForegroundColor Cyan
oc get all -l app=$AppName
Write-Host ""

# 브라우저에서 열기 옵션
$openBrowser = Read-Host "브라우저에서 애플리케이션을 여시겠습니까? (Y/N)"
if ($openBrowser -eq "Y" -or $openBrowser -eq "y") {
    Write-Host "브라우저를 여는 중..." -ForegroundColor Yellow
    Start-Process "http://$routeUrl"
}

Write-Host ""
Write-Host "유용한 명령어:" -ForegroundColor Cyan
Write-Host "  Pod 상태 확인:   oc get pods" -ForegroundColor White
Write-Host "  로그 확인:       oc logs -f deployment/$AppName" -ForegroundColor White
Write-Host "  스케일링:        oc scale deployment $AppName --replicas=3" -ForegroundColor White
Write-Host "  재빌드:          oc start-build $AppName --from-dir=. --follow" -ForegroundColor White
Write-Host "  삭제:            oc delete all -l app=$AppName" -ForegroundColor White
Write-Host ""

Write-Host "✓ 배포 스크립트 실행 완료!" -ForegroundColor Green
