# CodeReady Containers (CRC) 설치 및 설정 가이드

Windows PC에서 CodeReady Containers를 설치하고 설정하는 완전한 가이드입니다.

## 목차

1. [시스템 요구사항](#시스템-요구사항)
2. [CRC 설치](#crc-설치)
3. [CRC 초기 설정](#crc-초기-설정)
4. [CRC 시작 및 중지](#crc-시작-및-중지)
5. [OpenShift CLI 설정](#openshift-cli-설정)
6. [트러블슈팅](#트러블슈팅)

---

## 시스템 요구사항

### 최소 사양
- **CPU**: 4 코어 (가상화 지원 필수)
- **메모리**: 9GB RAM (가용)
- **디스크**: 35GB 여유 공간
- **운영체제**: Windows 10/11 (64-bit)

### 권장 사양
- **CPU**: 6+ 코어
- **메모리**: 12GB+ RAM
- **디스크**: 50GB+ SSD
- **운영체제**: Windows 10/11 Pro (Hyper-V 지원)

### 필수 소프트웨어
- **Hyper-V** 또는 **VirtualBox** (가상화 플랫폼)
- **PowerShell** 5.0 이상
- **관리자 권한**

---

## CRC 설치

### 1. Hyper-V 활성화 (Windows Pro/Enterprise/Education)

```powershell
# PowerShell을 관리자 권한으로 실행

# Hyper-V 기능 활성화
Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V -All

# 시스템 재부팅 (필요시)
Restart-Computer
```

**GUI 방법:**
1. `제어판` → `프로그램` → `Windows 기능 켜기/끄기`
2. `Hyper-V` 체크
3. `확인` 클릭 후 재부팅

### 2. CRC 다운로드

#### 방법 1: 공식 웹사이트 (권장)

1. Red Hat 계정 생성 (무료)
   - https://console.redhat.com/

2. CRC 다운로드 페이지 접속
   - https://console.redhat.com/openshift/create/local

3. **Windows** 버전 다운로드
   - `crc-windows-amd64.zip` 파일 다운로드
   - **Pull Secret** 복사 (나중에 필요)

#### 방법 2: 직접 다운로드

```powershell
# 최신 버전 다운로드 (예시 URL, 버전에 따라 변경됨)
# https://developers.redhat.com/content-gateway/rest/mirror/pub/openshift-v4/clients/crc/latest/crc-windows-amd64.zip
```

### 3. CRC 설치

```powershell
# 다운로드한 ZIP 파일 압축 해제
# 예: C:\crc\

# 환경 변수에 CRC 경로 추가
$env:Path += ";C:\crc"

# 영구적으로 Path 추가 (시스템 환경 변수)
[Environment]::SetEnvironmentVariable(
    "Path",
    $env:Path + ";C:\crc",
    [EnvironmentVariableTarget]::User
)

# CRC 버전 확인
crc version
```

**수동 설치:**
1. `crc-windows-amd64.zip` 압축 해제
2. `C:\crc` 폴더로 이동
3. 시스템 환경 변수 `Path`에 `C:\crc` 추가

---

## CRC 초기 설정

### 1. CRC 설정

```powershell
# CRC 초기 설정 (최초 1회만)
crc setup

# 설정 확인
crc config view
```

**출력 예시:**
```
- Skip preflight checks             : false
- Bundle                            : ...
- CPUs                              : 4
- Memory                            : 9216
- Disk size                         : 31
- VM driver                         : hyperv
```

### 2. 리소스 조정 (선택사항)

시스템 사양에 맞게 리소스를 조정할 수 있습니다.

```powershell
# CPU 코어 수 설정 (기본: 4)
crc config set cpus 6

# 메모리 설정 (MB 단위, 기본: 9216 = 9GB)
crc config set memory 12288

# 디스크 크기 설정 (GB 단위, 기본: 31)
crc config set disk-size 50

# 설정 확인
crc config view
```

### 3. Pull Secret 준비

1. Red Hat 계정 로그인
2. https://console.redhat.com/openshift/create/local 접속
3. **Pull Secret** 복사
4. 텍스트 파일로 저장: `C:\crc\pull-secret.txt`

---

## CRC 시작 및 중지

### CRC 시작

```powershell
# CRC 시작 (Pull Secret 파일 경로 지정)
crc start -p C:\crc\pull-secret.txt

# 또는 Pull Secret을 직접 붙여넣기 (프롬프트 대기)
crc start
```

**시작 시간:** 첫 실행은 5-10분 소요 (이미지 다운로드)

**출력 예시:**
```
INFO Starting OpenShift cluster ... [waiting 3m]
INFO
INFO You can now run 'crc console' to access the OpenShift Web Console
...
To login as a regular user, use the 'developer' credentials
To login as an administrator, use the 'kubeadmin' credentials
```

### CRC 상태 확인

```powershell
# CRC 상태
crc status

# 상세 정보
crc console --credentials
```

**출력 예시:**
```
CRC VM:          Running
OpenShift:       Running (v4.x.x)
RAM Usage:       9216MB of 16384MB
Disk Usage:      20GB of 31GB

To login as a regular user, run 'oc login -u developer -p developer https://api.crc.testing:6443'.
To login as an admin, run 'oc login -u kubeadmin -p <password> https://api.crc.testing:6443'.
```

### CRC 중지

```powershell
# CRC 정상 종료
crc stop

# 강제 종료 (권장하지 않음)
crc stop -f
```

### CRC 재시작

```powershell
# CRC 재시작
crc stop
crc start
```

### CRC 삭제 (완전 제거)

```powershell
# CRC 인스턴스 삭제
crc delete

# CRC 설정 초기화
crc cleanup
```

---

## OpenShift CLI 설정

### 1. oc CLI 설치

CRC에는 `oc` CLI가 포함되어 있습니다.

```powershell
# CRC에서 제공하는 oc 경로 확인
crc oc-env

# 출력된 명령어 실행 (예시)
# $Env:PATH = "C:\Users\YourUser\.crc\bin\oc;$Env:PATH"

# oc 버전 확인
oc version
```

**영구적으로 Path 추가:**

```powershell
# CRC의 oc 경로를 환경 변수에 추가
$crcOcPath = "$env:USERPROFILE\.crc\bin\oc"
[Environment]::SetEnvironmentVariable(
    "Path",
    $env:Path + ";$crcOcPath",
    [EnvironmentVariableTarget]::User
)
```

### 2. OpenShift 로그인

```powershell
# Developer 계정으로 로그인
oc login -u developer -p developer https://api.crc.testing:6443

# 현재 사용자 확인
oc whoami

# 프로젝트 확인
oc projects
```

**Admin 계정으로 로그인:**

```powershell
# kubeadmin 비밀번호 확인
crc console --credentials

# kubeadmin으로 로그인
oc login -u kubeadmin -p <password-from-output> https://api.crc.testing:6443
```

### 3. 웹 콘솔 접속

```powershell
# 웹 콘솔 열기 (기본 브라우저)
crc console

# 또는 직접 접속
# https://console-openshift-console.apps-crc.testing
```

**로그인 정보:**
- **Developer**:
  - Username: `developer`
  - Password: `developer`
- **Administrator**:
  - Username: `kubeadmin`
  - Password: `crc console --credentials` 출력 확인

---

## CRC 관리

### 유용한 명령어

```powershell
# CRC 버전 확인
crc version

# CRC 설정 확인
crc config view

# CRC IP 주소 확인
crc ip

# CRC 로그 확인
crc logs

# Pull Secret 파일 위치
$env:USERPROFILE\.crc\machines\crc\pull-secret

# CRC VM 정보
crc status
```

### 네트워크 설정

CRC는 자동으로 다음 도메인을 사용합니다:
- **API 서버**: `https://api.crc.testing:6443`
- **웹 콘솔**: `https://console-openshift-console.apps-crc.testing`
- **애플리케이션 Route**: `*.apps-crc.testing`

**DNS 확인:**

```powershell
# hosts 파일 확인 (CRC가 자동으로 추가)
notepad C:\Windows\System32\drivers\etc\hosts

# 예상 내용:
# 192.168.130.11  api.crc.testing
# 192.168.130.11  console-openshift-console.apps-crc.testing
# ...
```

### 방화벽 설정

CRC는 자동으로 방화벽 규칙을 추가하지만, 필요시 수동 설정:

```powershell
# PowerShell 관리자 권한으로 실행

# 방화벽 규칙 확인
Get-NetFirewallRule -DisplayName "*crc*"

# 필요시 포트 열기
New-NetFirewallRule -DisplayName "CRC API" -Direction Inbound -LocalPort 6443 -Protocol TCP -Action Allow
New-NetFirewallRule -DisplayName "CRC HTTP" -Direction Inbound -LocalPort 80,443 -Protocol TCP -Action Allow
```

---

## 트러블슈팅

### 문제 1: CRC 시작 실패

**증상:**
```
ERRO Failed to start: ...
```

**해결:**

```powershell
# CRC 정리 및 재시작
crc stop
crc delete
crc cleanup
crc setup
crc start -p C:\crc\pull-secret.txt
```

### 문제 2: Hyper-V 충돌

**증상:**
```
ERROR Hyper-V not available
```

**해결:**

```powershell
# Hyper-V 상태 확인
Get-WindowsOptionalFeature -FeatureName Microsoft-Hyper-V-All -Online

# Hyper-V 활성화
Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V -All

# 재부팅 후 다시 시도
Restart-Computer
```

### 문제 3: 메모리 부족

**증상:**
```
Not enough memory available
```

**해결:**

```powershell
# 다른 프로그램 종료 후

# 메모리 줄이기 (최소 9GB)
crc config set memory 9216
crc stop
crc start
```

### 문제 4: DNS 문제 (Route 접근 불가)

**증상:**
```
Cannot resolve apps-crc.testing
```

**해결:**

```powershell
# CRC IP 확인
crc ip
# 예: 192.168.130.11

# hosts 파일 수동 추가 (관리자 권한)
notepad C:\Windows\System32\drivers\etc\hosts

# 다음 라인 추가:
# 192.168.130.11  api.crc.testing
# 192.168.130.11  console-openshift-console.apps-crc.testing
# 192.168.130.11  oauth-openshift.apps-crc.testing

# DNS 캐시 초기화
ipconfig /flushdns

# 테스트
ping api.crc.testing
```

### 문제 5: Pull Secret 오류

**증상:**
```
Invalid pull secret
```

**해결:**

1. https://console.redhat.com/openshift/create/local 접속
2. 새 Pull Secret 복사
3. 파일로 저장: `C:\crc\pull-secret.txt`
4. CRC 재시작:

```powershell
crc stop
crc start -p C:\crc\pull-secret.txt
```

### 문제 6: 포트 충돌

**증상:**
```
Port already in use
```

**해결:**

```powershell
# 포트 사용 확인 (6443, 80, 443)
netstat -ano | findstr ":6443"
netstat -ano | findstr ":443"

# 충돌하는 프로세스 종료
taskkill /PID <PID> /F

# CRC 재시작
crc stop
crc start
```

### 문제 7: 디스크 공간 부족

**증상:**
```
Not enough disk space
```

**해결:**

```powershell
# CRC 캐시 및 이미지 정리
crc delete
Remove-Item -Recurse -Force "$env:USERPROFILE\.crc\cache"

# 디스크 정리 후 재설치
crc setup
crc start
```

### 문제 8: VPN 또는 프록시 문제

**증상:**
```
Cannot connect to CRC
```

**해결:**

```powershell
# VPN 비활성화 후 시도

# 프록시 설정 (필요시)
$env:HTTP_PROXY = "http://proxy:port"
$env:HTTPS_PROXY = "http://proxy:port"
$env:NO_PROXY = ".crc.testing,192.168.130.11"

crc start
```

---

## 성능 최적화

### 1. 리소스 최적화

```powershell
# 시스템 사양에 맞게 조정
crc config set cpus 6
crc config set memory 12288
crc config set disk-size 50

# 변경 사항 적용
crc stop
crc start
```

### 2. 디스크 성능

- SSD 사용 권장
- CRC 데이터 경로: `%USERPROFILE%\.crc`
- 충분한 여유 공간 확보 (50GB+)

### 3. 네트워크 성능

```powershell
# 불필요한 네트워크 서비스 비활성화
# VPN, 프록시 등이 성능에 영향을 줄 수 있음
```

---

## CRC 제거

### 완전 제거

```powershell
# CRC 인스턴스 삭제
crc delete

# CRC 정리
crc cleanup

# CRC 폴더 삭제
Remove-Item -Recurse -Force "$env:USERPROFILE\.crc"
Remove-Item -Recurse -Force "C:\crc"

# 환경 변수에서 제거
# 시스템 속성 → 고급 → 환경 변수 → Path 편집

# hosts 파일 정리
notepad C:\Windows\System32\drivers\etc\hosts
# *.crc.testing 관련 라인 삭제
```

---

## 유용한 팁

### 1. 자동 시작 스크립트

```powershell
# start-crc.ps1
Write-Host "Starting CRC..." -ForegroundColor Green
crc start

if ($?) {
    Write-Host "CRC started successfully!" -ForegroundColor Green
    crc status
    Write-Host "`nOpening console..." -ForegroundColor Yellow
    Start-Sleep -Seconds 5
    crc console
} else {
    Write-Host "Failed to start CRC" -ForegroundColor Red
}
```

### 2. 로그인 별칭

```powershell
# PowerShell 프로필에 추가 ($PROFILE)
function crc-dev {
    oc login -u developer -p developer https://api.crc.testing:6443
}

function crc-admin {
    $password = (crc console --credentials | Select-String "kubeadmin" | ForEach-Object { $_ -replace '.*password: ', '' })
    oc login -u kubeadmin -p $password https://api.crc.testing:6443
}

# 사용법:
# crc-dev
# crc-admin
```

### 3. 빠른 재시작

```powershell
# restart-crc.ps1
Write-Host "Restarting CRC..." -ForegroundColor Yellow
crc stop
Start-Sleep -Seconds 5
crc start

if ($?) {
    Write-Host "CRC restarted successfully!" -ForegroundColor Green
    crc status
}
```

---

## 참고 자료

- [CRC 공식 문서](https://crc.dev/crc/)
- [Red Hat OpenShift Local](https://developers.redhat.com/products/openshift-local/overview)
- [OpenShift 문서](https://docs.openshift.com/)
- [CRC GitHub](https://github.com/crc-org/crc)

---

## 시스템 점검 체크리스트

배포 전 다음 사항을 확인하세요:

- [ ] Hyper-V가 활성화되어 있는가?
- [ ] 최소 9GB RAM이 가용한가?
- [ ] 35GB 이상의 디스크 여유 공간이 있는가?
- [ ] `crc status`가 "Running"을 표시하는가?
- [ ] `oc whoami`가 정상적으로 동작하는가?
- [ ] `ping api.crc.testing`이 응답하는가?
- [ ] 웹 콘솔에 접속할 수 있는가?

모든 항목이 체크되었다면 애플리케이션 배포를 시작할 수 있습니다! 🚀
