# 빠른 시작 가이드 (CRC 환경)

이 가이드는 CodeReady Containers (CRC) 환경에서 5분 안에 Nginx 애플리케이션을 배포하는 방법을 설명합니다.

## 전제 조건

- ✅ **CodeReady Containers (CRC)** 설치 및 실행 중
- ✅ **OpenShift CLI (oc)** 사용 가능
- ✅ **Windows PC** 환경
- ❌ GitHub 계정 **불필요** (로컬 빌드 사용)

> **CRC 설치가 안 되어 있다면**: [CRC_SETUP_GUIDE.md](./CRC_SETUP_GUIDE.md) 참조

## 방법 1: 로컬 소스로 직접 빌드 (CRC 환경 권장) ⚡

### 1단계: CRC 시작 및 로그인

```powershell
# PowerShell에서 실행

# CRC 시작 (이미 실행 중이면 생략)
crc start

# CRC 상태 확인
crc status

# Developer 계정으로 로그인
oc login -u developer -p developer https://api.crc.testing:6443

# 현재 사용자 확인
oc whoami
```

### 2단계: 프로젝트 생성

```powershell
# 새 프로젝트 생성
oc new-project nginx-demo

# 현재 프로젝트 확인
oc project
```

### 3단계: 로컬 소스로 빌드 및 배포

```powershell
# 프로젝트 디렉토리로 이동
cd C:\Users\mih\nginx-openshift-demo

# Binary BuildConfig 생성
oc new-build --name=nginx-app --binary --strategy=docker

# 로컬 소스로 빌드 시작
oc start-build nginx-app --from-dir=. --follow

# Deployment 생성
oc new-app nginx-app --name=nginx-app

# Service 확인 (자동 생성됨)
oc get svc

# Route 생성 (외부 접근)
oc expose service nginx-app
```

### 4단계: 애플리케이션 확인

```powershell
# Pod 상태 확인
oc get pods

# Route URL 확인
oc get route nginx-app

# 브라우저에서 열기
$route = oc get route nginx-app -o jsonpath='{.spec.host}'
Start-Process "http://$route"

# 또는 curl로 테스트
curl http://$route
```

### 5단계: 웹 콘솔에서 확인 (선택사항)

```powershell
# OpenShift 웹 콘솔 열기
crc console

# 로그인 정보:
# Username: developer
# Password: developer
```

✅ **완료!** 애플리케이션이 배포되었습니다.

**배포된 URL 예시**: `http://nginx-app-nginx-demo.apps-crc.testing`

---

## 방법 2: YAML 매니페스트 사용 📋

### 1단계: CRC 로그인 및 프로젝트 생성

```powershell
# Developer 계정으로 로그인
oc login -u developer -p developer https://api.crc.testing:6443

# 프로젝트 생성
oc new-project nginx-demo
```

### 2단계: 먼저 빌드 수행

```powershell
# 프로젝트 디렉토리로 이동
cd C:\Users\mih\nginx-openshift-demo

# Binary BuildConfig 생성 및 빌드
oc new-build --name=nginx-app --binary --strategy=docker
oc start-build nginx-app --from-dir=. --follow
```

### 3단계: YAML 매니페스트 배포

```powershell
# Deployment 생성
oc apply -f openshift/deployment.yaml

# Service 생성
oc apply -f openshift/service.yaml

# Route 생성
oc apply -f openshift/route.yaml

# ConfigMap 생성 (선택사항)
oc apply -f openshift/configmap.yaml
```

### 4단계: 확인

```powershell
# 모든 리소스 확인
oc get all

# Route URL로 접속
$route = oc get route nginx-app -o jsonpath='{.spec.host}'
Start-Process "http://$route"
```

---

## 방법 3: GitHub에서 배포 (선택사항) 🔧

GitHub 저장소를 사용하는 방법입니다.

### 1단계: GitHub 저장소 준비

```powershell
# 현재 디렉토리에서 Git 초기화
cd C:\Users\mih\nginx-openshift-demo
git init
git add .
git commit -m "Initial commit"

# GitHub에 새 저장소 생성 후
git remote add origin https://github.com/<your-username>/nginx-openshift-demo.git
git branch -M main
git push -u origin main
```

### 2단계: CRC 로그인

```powershell
oc login -u developer -p developer https://api.crc.testing:6443
oc new-project nginx-demo
```

### 3단계: GitHub에서 배포

```powershell
# GitHub 저장소에서 직접 배포
oc new-app https://github.com/<your-username>/nginx-openshift-demo.git `
  --name=nginx-app `
  --strategy=docker

# 빌드 진행 확인
oc logs -f bc/nginx-app

# Route 생성
oc expose service nginx-app

# 확인
oc get all
```

---

## 주요 명령어 요약

### CRC 관리
```powershell
# CRC 시작
crc start

# CRC 상태 확인
crc status

# CRC 중지
crc stop

# 웹 콘솔 열기
crc console

# 로그인 정보 확인
crc console --credentials
```

### 배포 확인
```powershell
# 모든 리소스 확인
oc get all

# Pod 상태
oc get pods

# 로그 확인
oc logs -f deployment/nginx-app

# Route URL
oc get route nginx-app

# 브라우저에서 열기
$route = oc get route nginx-app -o jsonpath='{.spec.host}'
Start-Process "http://$route"
```

### 스케일링
```powershell
# 3개로 확장
oc scale deployment nginx-app --replicas=3

# 확인
oc get pods
```

### 업데이트 (로컬 빌드)
```powershell
# 코드 변경 후
cd C:\Users\mih\nginx-openshift-demo

# 재빌드
oc start-build nginx-app --from-dir=. --follow

# 자동으로 새 Pod가 배포됨
oc get pods -w
```

### 삭제
```powershell
# 전체 프로젝트 삭제
oc delete project nginx-demo

# 또는 개별 리소스 삭제
oc delete all -l app=nginx-app

# BuildConfig와 ImageStream도 삭제
oc delete bc/nginx-app
oc delete is/nginx-app
```

---

## 트러블슈팅

### CRC가 시작되지 않는 경우

```powershell
# CRC 상태 확인
crc status

# CRC 정리 및 재시작
crc stop
crc delete
crc setup
crc start
```

### Pod가 시작되지 않는 경우

```powershell
# Pod 상태 확인
oc get pods

# 상세 정보 확인
oc describe pod <pod-name>

# 로그 확인
oc logs <pod-name>

# 이벤트 확인
oc get events --sort-by='.lastTimestamp'
```

### 빌드 실패

```powershell
# 빌드 로그 확인
oc logs -f bc/nginx-app

# 빌드 재시작
cd C:\Users\mih\nginx-openshift-demo
oc start-build nginx-app --from-dir=. --follow
```

### Route 접근 불가 (DNS 문제)

```powershell
# CRC IP 확인
crc ip

# hosts 파일 확인 (관리자 권한으로)
notepad C:\Windows\System32\drivers\etc\hosts

# DNS 캐시 초기화
ipconfig /flushdns

# Route 확인
oc get route
oc describe route nginx-app

# ping 테스트
ping api.crc.testing
```

---

## 다음 단계

배포가 완료되었다면:

1. ✅ **CRC 웹 콘솔**: `crc console` 명령어로 GUI 확인
2. ✅ **모니터링 설정**: 웹 콘솔에서 메트릭 확인
3. ✅ **자동 스케일링**: HPA 설정 (`oc autoscale`)
4. ✅ **로컬 개발 반복**: 코드 수정 → `oc start-build` → 자동 배포
5. ✅ **상세 가이드 참조**: 문서 목록 확인

---

## 유용한 링크

- 📘 [CRC 설치 및 설정 가이드](./CRC_SETUP_GUIDE.md) - **CRC 환경 완전 가이드**
- 📘 [상세 배포 가이드](./DEPLOYMENT_GUIDE.md)
- 📘 [OpenShift 명령어 참조](./OPENSHIFT_COMMANDS_REFERENCE.md)
- 📘 [README](./README.md)

---

## CRC 특화 팁

### 로컬 개발 워크플로우

```powershell
# 1. 코드 수정 (html/index.html 등)
notepad html\index.html

# 2. 재빌드
oc start-build nginx-app --from-dir=. --follow

# 3. 자동으로 새 Pod 배포됨 (롤링 업데이트)
# 4. 브라우저 새로고침하여 확인
```

### PowerShell 프로필 설정

```powershell
# PowerShell 프로필 열기
notepad $PROFILE

# 다음 내용 추가:
function Start-CRC {
    crc start
    oc login -u developer -p developer https://api.crc.testing:6443
}

function Stop-CRC {
    crc stop
}

function Open-CRCConsole {
    crc console
}

# 사용법:
# Start-CRC
# Stop-CRC
# Open-CRCConsole
```

### 빠른 로그인 스크립트

```powershell
# login-crc.ps1
$ErrorActionPreference = "Stop"

Write-Host "Logging in to CRC..." -ForegroundColor Green
oc login -u developer -p developer https://api.crc.testing:6443

if ($?) {
    Write-Host "Successfully logged in!" -ForegroundColor Green
    oc project
    oc get all
}

# 사용법:
# .\login-crc.ps1
```

---

## 도움이 필요하신가요?

### CRC 명령어

```powershell
# CRC 도움말
crc help

# CRC 버전
crc version

# CRC 상태
crc status
```

### OpenShift CLI 도움말

```powershell
# OpenShift CLI 도움말
oc help

# 특정 명령어 도움말
oc <command> --help

# 리소스 설명
oc explain <resource>
```

---

## CRC 환경 체크리스트

배포 전 확인사항:

- [ ] CRC가 실행 중인가? (`crc status`)
- [ ] OpenShift에 로그인되었는가? (`oc whoami`)
- [ ] 프로젝트가 생성되었는가? (`oc project`)
- [ ] DNS가 정상 작동하는가? (`ping api.crc.testing`)
- [ ] 충분한 디스크 공간이 있는가? (10GB+)

**축하합니다!** 🎉 CRC 환경에서 OpenShift에 성공적으로 애플리케이션을 배포했습니다!
