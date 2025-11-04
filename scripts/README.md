# PowerShell 스크립트 모음

CRC 환경에서 애플리케이션을 쉽게 관리하기 위한 PowerShell 스크립트 모음입니다.

## 스크립트 목록

### 1. start-crc.ps1
CRC를 시작하고 OpenShift에 자동으로 로그인합니다.

**사용법:**
```powershell
.\scripts\start-crc.ps1
```

**기능:**
- CRC 상태 확인
- CRC 시작 (실행 중이 아닌 경우)
- OpenShift에 developer 계정으로 자동 로그인
- CRC 정보 표시
- 웹 콘솔 열기 옵션

---

### 2. deploy-app.ps1
Nginx 애플리케이션을 처음부터 배포합니다.

**사용법:**
```powershell
.\scripts\deploy-app.ps1
```

**파라미터:**
```powershell
# 프로젝트 이름과 앱 이름 지정
.\scripts\deploy-app.ps1 -ProjectName "my-project" -AppName "my-nginx"
```

**기능:**
- OpenShift 로그인 확인
- 프로젝트 생성/확인
- BuildConfig 생성
- 로컬 소스로 빌드
- Deployment 및 Service 생성
- Route 생성
- 배포 정보 출력
- 브라우저에서 열기 옵션

**실행 단계:**
1. [1/6] OpenShift 로그인 확인
2. [2/6] 프로젝트 생성/확인
3. [3/6] BuildConfig 생성
4. [4/6] 애플리케이션 빌드 (2-5분)
5. [5/6] Deployment 및 Service 생성
6. [6/6] Route 생성

---

### 3. rebuild-app.ps1
코드 변경 후 애플리케이션을 재빌드합니다.

**사용법:**
```powershell
# 코드 수정 후
.\scripts\rebuild-app.ps1
```

**파라미터:**
```powershell
# 앱 이름 지정
.\scripts\rebuild-app.ps1 -AppName "my-nginx"
```

**기능:**
- OpenShift 로그인 확인
- 로컬 소스로 재빌드
- 빌드 로그 실시간 표시
- Pod 상태 확인
- Route URL 표시

**사용 시나리오:**
```powershell
# 1. HTML 파일 수정
notepad html\index.html

# 2. 재빌드
.\scripts\rebuild-app.ps1

# 3. 브라우저 새로고침하여 확인
```

---

### 4. cleanup.ps1
배포된 애플리케이션을 정리합니다.

**사용법:**
```powershell
# 애플리케이션 리소스만 삭제
.\scripts\cleanup.ps1

# 프로젝트 전체 삭제
.\scripts\cleanup.ps1 -DeleteProject
```

**파라미터:**
```powershell
# 프로젝트 이름 지정
.\scripts\cleanup.ps1 -ProjectName "my-project"

# 프로젝트 전체 삭제
.\scripts\cleanup.ps1 -ProjectName "my-project" -DeleteProject
```

**기능:**
- OpenShift 로그인 확인
- 삭제할 리소스 목록 표시
- 확인 후 삭제 진행
- 선택적 프로젝트 삭제

**삭제되는 리소스:**
- Deployment
- Service
- Route
- BuildConfig
- ImageStream
- ConfigMap (app=nginx-app 라벨)

---

## 전체 워크플로우

### 처음 배포하기

```powershell
# 1. CRC 시작 및 로그인
.\scripts\start-crc.ps1

# 2. 애플리케이션 배포
.\scripts\deploy-app.ps1

# 브라우저에서 애플리케이션 확인
```

### 개발 및 업데이트

```powershell
# 1. 코드 수정
notepad html\index.html

# 2. 재빌드
.\scripts\rebuild-app.ps1

# 3. 브라우저에서 확인 (새로고침)
```

### 정리하기

```powershell
# 애플리케이션만 삭제 (프로젝트 유지)
.\scripts\cleanup.ps1

# 프로젝트까지 모두 삭제
.\scripts\cleanup.ps1 -DeleteProject
```

---

## 실행 정책 설정

PowerShell 스크립트를 처음 실행하는 경우, 실행 정책을 변경해야 할 수 있습니다.

```powershell
# 현재 실행 정책 확인
Get-ExecutionPolicy

# 실행 정책 변경 (관리자 권한 필요)
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

# 또는 한 번만 허용
PowerShell -ExecutionPolicy Bypass -File .\scripts\deploy-app.ps1
```

---

## PowerShell 프로필 설정

자주 사용하는 명령어를 PowerShell 프로필에 추가할 수 있습니다.

```powershell
# PowerShell 프로필 열기
notepad $PROFILE

# 다음 내용 추가:
function Deploy-Nginx {
    Set-Location C:\Users\mih\nginx-openshift-demo
    .\scripts\deploy-app.ps1
}

function Rebuild-Nginx {
    Set-Location C:\Users\mih\nginx-openshift-demo
    .\scripts\rebuild-app.ps1
}

function Start-OpenShift {
    .\scripts\start-crc.ps1
}

Set-Alias -Name deploy -Value Deploy-Nginx
Set-Alias -Name rebuild -Value Rebuild-Nginx
Set-Alias -Name startcrc -Value Start-OpenShift

# 사용법:
# deploy      # 배포
# rebuild     # 재빌드
# startcrc    # CRC 시작
```

---

## 트러블슈팅

### 스크립트 실행 오류

**오류:** `스크립트를 로드할 수 없습니다.`
```powershell
# 해결: 실행 정책 변경
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

**오류:** `oc: 용어가 cmdlet, 함수, 스크립트 파일 또는 실행할 수 있는 프로그램 이름으로 인식되지 않습니다.`
```powershell
# 해결: oc CLI 경로 추가
crc oc-env
# 출력된 명령어 실행
```

**오류:** `CRC 시작 실패`
```powershell
# 해결: CRC 정리 및 재시작
crc stop
crc delete
crc setup
crc start
```

### 빌드 실패

```powershell
# 빌드 로그 확인
oc logs -f bc/nginx-app

# Dockerfile 문법 확인
# 프로젝트 디렉토리에 있는지 확인
Get-Location
```

### DNS 문제

```powershell
# CRC IP 확인
crc ip

# hosts 파일 확인 (관리자 권한)
notepad C:\Windows\System32\drivers\etc\hosts

# DNS 캐시 초기화
ipconfig /flushdns
```

---

## 빠른 참조

### 한 줄 명령어

```powershell
# 전체 배포 (CRC 시작 → 배포)
crc start; oc login -u developer -p developer https://api.crc.testing:6443; .\scripts\deploy-app.ps1

# 빠른 재빌드
cd C:\Users\mih\nginx-openshift-demo; .\scripts\rebuild-app.ps1

# 전체 정리
.\scripts\cleanup.ps1 -DeleteProject; crc stop
```

### 수동 명령어와 비교

**스크립트 사용:**
```powershell
.\scripts\deploy-app.ps1  # 한 줄로 전체 배포
```

**수동 명령어:**
```powershell
oc login -u developer -p developer https://api.crc.testing:6443
oc new-project nginx-demo
oc new-build --name=nginx-app --binary --strategy=docker
oc start-build nginx-app --from-dir=. --follow
oc new-app nginx-app --name=nginx-app
oc expose service nginx-app
oc get route nginx-app
```

---

## 유용한 팁

1. **스크립트 위치**: 항상 프로젝트 루트 디렉토리에서 실행
2. **로그 확인**: 빌드 중 오류 발생 시 로그를 자세히 확인
3. **점진적 배포**: 처음에는 각 단계를 수동으로 실행하며 이해하기
4. **백업**: 중요한 변경 전 코드 백업하기
5. **테스트**: 로컬에서 Podman으로 먼저 테스트하기

---

## 참고 자료

- [빠른 시작 가이드](../QUICK_START.md)
- [CRC 설치 가이드](../CRC_SETUP_GUIDE.md)
- [상세 배포 가이드](../DEPLOYMENT_GUIDE.md)
- [OpenShift 명령어 참조](../OPENSHIFT_COMMANDS_REFERENCE.md)
