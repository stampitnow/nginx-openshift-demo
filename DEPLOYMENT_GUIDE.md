# OpenShift Nginx 배포 상세 가이드 (CRC 환경)

이 문서는 **CodeReady Containers (CRC)** 환경에서 Nginx 애플리케이션을 배포하는 전체 프로세스를 단계별로 설명합니다.

> 📘 **CRC 설치가 처음이신가요?** [CRC_SETUP_GUIDE.md](./CRC_SETUP_GUIDE.md) 문서를 먼저 확인하세요!

## 목차

1. [사전 준비](#사전-준비)
2. [로컬 테스트](#로컬-테스트)
3. [GitHub 저장소 설정 (선택사항)](#github-저장소-설정-선택사항)
4. [OpenShift 배포 (CRC)](#openshift-배포-crc)
5. [배포 확인 및 테스트](#배포-확인-및-테스트)
6. [관리 및 운영](#관리-및-운영)
7. [트러블슈팅](#트러블슈팅)

---

## 사전 준비

### 1. CRC 환경 확인

#### CRC 설치 및 실행 확인

```powershell
# CRC 버전 확인
crc version

# CRC 상태 확인
crc status

# CRC가 실행 중이 아니면 시작
crc start
```

**예상 출력:**
```
CRC VM:          Running
OpenShift:       Running (v4.x.x)
RAM Usage:       9216MB of 16384MB
Disk Usage:      20GB of 31GB
```

#### OpenShift CLI (oc) 설치

CRC에는 `oc` CLI가 포함되어 있습니다.

```powershell
# CRC의 oc 환경 변수 설정
crc oc-env

# 출력된 명령어 실행 (예시)
$Env:PATH = "C:\Users\mih\.crc\bin\oc;$Env:PATH"

# oc 버전 확인
oc version
```

**oc CLI 영구 경로 추가:**

```powershell
# PowerShell 프로필 열기
notepad $PROFILE

# 다음 내용 추가:
$Env:PATH = "$env:USERPROFILE\.crc\bin\oc;$Env:PATH"
```

### 2. CRC OpenShift 로그인

#### Developer 계정으로 로그인 (권장)

```powershell
# Developer 계정으로 로그인
oc login -u developer -p developer https://api.crc.testing:6443

# 현재 사용자 확인
oc whoami
# 출력: developer

# 프로젝트 목록 확인
oc projects
```

#### Admin 계정으로 로그인 (필요시)

```powershell
# kubeadmin 비밀번호 확인
crc console --credentials

# kubeadmin으로 로그인
oc login -u kubeadmin -p <password-from-output> https://api.crc.testing:6443

# 현재 사용자 확인
oc whoami
# 출력: kubeadmin
```

#### 로그인 확인

```powershell
# 현재 사용자 확인
oc whoami

# 현재 서버 확인
oc whoami --show-server
# 출력: https://api.crc.testing:6443

# 현재 컨텍스트 확인
oc config current-context

# 프로젝트 목록 확인
oc projects
```

---

## 로컬 테스트

CRC 배포 전에 로컬에서 애플리케이션을 테스트하는 것이 좋습니다.

### Podman Desktop으로 로컬 테스트 (권장)

Windows에서 Podman은 OpenShift와 더 유사한 환경을 제공합니다.

```powershell
# 프로젝트 디렉토리로 이동
cd C:\Users\mih\nginx-openshift-demo

# Podman 이미지 빌드
podman build -t nginx-app:latest .

# 컨테이너 실행 (임의의 UID로 실행하여 OpenShift 환경 시뮬레이션)
podman run -d -p 8080:8080 --user 1000:0 --name nginx-test nginx-app:latest

# 브라우저에서 확인
Start-Process "http://localhost:8080"

# 또는 curl로 테스트
curl http://localhost:8080

# Health check 테스트
curl http://localhost:8080/health

# 로그 확인
podman logs nginx-test

# 정리
podman stop nginx-test
podman rm nginx-test
```

### Docker Desktop으로 로컬 테스트 (대안)

```powershell
# 프로젝트 디렉토리로 이동
cd C:\Users\mih\nginx-openshift-demo

# Docker 이미지 빌드
docker build -t nginx-app:latest .

# 컨테이너 실행
docker run -d -p 8080:8080 --name nginx-test nginx-app:latest

# 브라우저에서 확인
Start-Process "http://localhost:8080"

# 로그 확인
docker logs nginx-test

# 정리
docker stop nginx-test
docker rm nginx-test
```

### 로컬 테스트 체크리스트

- [ ] 이미지 빌드 성공
- [ ] 컨테이너 시작 성공
- [ ] http://localhost:8080 접속 가능
- [ ] /health 엔드포인트 응답 확인
- [ ] /ready 엔드포인트 응답 확인
- [ ] 에러 페이지 (404, 50x) 테스트

---

## GitHub 저장소 설정 (선택사항)

> 💡 **CRC 환경에서는 GitHub가 필수가 아닙니다!** 로컬 소스로 직접 빌드할 수 있습니다.
>
> GitHub를 사용하는 경우만 이 섹션을 따라하세요.

### 1. GitHub 저장소 생성

1. https://github.com 접속
2. **New repository** 클릭
3. 저장소 이름: `nginx-openshift-demo`
4. Public 또는 Private 선택
5. **Create repository** 클릭

### 2. 로컬 저장소 초기화 및 푸시

```powershell
# Git 초기화
cd C:\Users\mih\nginx-openshift-demo
git init

# 파일 추가
git add .

# 첫 커밋
git commit -m "Initial commit: OpenShift Nginx demo application"

# 원격 저장소 연결
git remote add origin https://github.com/<your-username>/nginx-openshift-demo.git

# 푸시
git branch -M main
git push -u origin main
```

### 3. 저장소 설정 확인

- **Public 저장소** (권장): CRC에서 바로 접근 가능
- **Private 저장소**: Personal Access Token 필요

**Private 저장소 사용 시:**

```powershell
# GitHub Personal Access Token 생성
# Settings → Developer settings → Personal access tokens → Generate new token
# repo 권한 선택

# Secret 생성
oc create secret generic github-secret \
  --from-literal=username=<your-username> \
  --from-literal=password=<your-token> \
  --type=kubernetes.io/basic-auth

# BuildConfig에 secret 연결
oc set build-secret --source bc/nginx-app github-secret
```

---

## OpenShift 배포 (CRC)

### 방법 1: 로컬 소스로 직접 빌드 (CRC 권장) ⚡

CRC 환경에서는 GitHub 없이 로컬 소스를 직접 사용하는 것이 가장 빠릅니다.

```powershell
# 1. 프로젝트 생성
oc new-project nginx-demo

# 2. 프로젝트 디렉토리로 이동
cd C:\Users\mih\nginx-openshift-demo

# 3. Binary BuildConfig 생성
oc new-build --name=nginx-app --binary --strategy=docker

# 4. 로컬 소스로 빌드
oc start-build nginx-app --from-dir=. --follow

# 5. Deployment 생성
oc new-app nginx-app --name=nginx-app

# 6. Route 생성 (외부 접근)
oc expose service nginx-app

# 7. Route URL 확인
oc get route nginx-app

# 8. 브라우저에서 열기
$route = oc get route nginx-app -o jsonpath='{.spec.host}'
Start-Process "http://$route"
```

**또는 자동화 스크립트 사용:**

```powershell
# 전체 배포 자동화
.\scripts\deploy-app.ps1
```

### 방법 2: YAML 매니페스트 사용

먼저 빌드를 수행한 후 YAML을 적용합니다.

```powershell
# 1. 프로젝트 생성
oc new-project nginx-demo

# 2. 먼저 빌드 수행 (방법 1의 3-4단계)
cd C:\Users\mih\nginx-openshift-demo
oc new-build --name=nginx-app --binary --strategy=docker
oc start-build nginx-app --from-dir=. --follow

# 3. Deployment 적용
oc apply -f openshift/deployment.yaml

# 4. Service 적용
oc apply -f openshift/service.yaml

# 5. Route 적용
oc apply -f openshift/route.yaml

# 6. ConfigMap 적용 (선택사항)
oc apply -f openshift/configmap.yaml
```

### 방법 3: GitHub에서 배포 (선택사항)

GitHub 저장소를 사용하는 경우:

```powershell
# 1. 프로젝트 생성
oc new-project nginx-demo

# 2. GitHub 저장소에서 애플리케이션 생성
oc new-app https://github.com/<your-username>/nginx-openshift-demo.git `
  --name=nginx-app `
  --strategy=docker

# 3. 빌드 진행 상황 확인
oc logs -f bc/nginx-app

# 4. 라우트 생성
oc expose service nginx-app

# 5. Route URL 확인
oc get route nginx-app
```

### 방법 4: CRC 웹 콘솔 사용

```powershell
# 웹 콘솔 열기
crc console
```

1. **로그인**
   - Username: `developer`
   - Password: `developer`

2. **Developer Perspective로 전환**
   - 좌측 상단에서 "Developer" 선택

3. **프로젝트 생성**
   - Project → Create Project
   - Name: `nginx-demo`
   - Display Name: `Nginx Demo`
   - **Create** 클릭

4. **애플리케이션 추가**
   - **"+Add"** 클릭
   - **Import from Git** 선택 (GitHub 사용 시)
     - Git Repo URL: `https://github.com/<your-username>/nginx-openshift-demo.git`
     - Import Strategy: **Dockerfile** 선택
   - 또는 **Container images** 선택 (빌드한 이미지 사용 시)
     - Image name: `nginx-app:latest`
   - Application Name: `nginx-app`
   - Name: `nginx-app`
   - **Create Route to the Application** 체크
   - **Create** 클릭

5. **배포 확인**
   - Topology 뷰에서 애플리케이션 확인
   - Pod 상태가 "Running"이 되면 완료
   - Route 아이콘 클릭하여 브라우저에서 확인

---

## 배포 확인 및 테스트

### 1. 배포 상태 확인

```powershell
# 모든 리소스 확인
oc get all

# Pod 상태 확인
oc get pods
oc get pods -w  # watch mode (Ctrl+C로 종료)

# Deployment 확인
oc get deployment

# Service 확인
oc get service
oc get svc

# Route 확인
oc get route
```

**예상 출력:**
```
NAME                        READY   STATUS    RESTARTS   AGE
pod/nginx-app-1-xxxxx       1/1     Running   0          2m

NAME                TYPE        CLUSTER-IP      EXTERNAL-IP   PORT(S)    AGE
service/nginx-app   ClusterIP   172.30.xxx.xxx  <none>        8080/TCP   2m

NAME                        READY   UP-TO-DATE   AVAILABLE   AGE
deployment.apps/nginx-app   1/1     1            1           2m

NAME                        HOST/PORT                                    ...
route.route/nginx-app       nginx-app-nginx-demo.apps-crc.testing       ...
```

### 2. 로그 확인

```powershell
# 애플리케이션 로그 (실시간)
oc logs -f deployment/nginx-app

# 특정 Pod 로그
$podName = oc get pods -l app=nginx-app -o jsonpath='{.items[0].metadata.name}'
oc logs -f $podName

# 최근 로그 (마지막 50줄)
oc logs deployment/nginx-app --tail=50

# 이전 컨테이너 로그 (crash 시)
oc logs $podName --previous

# 빌드 로그
oc logs -f bc/nginx-app

# 타임스탬프 포함
oc logs deployment/nginx-app --timestamps
```

### 3. 애플리케이션 접속 테스트

```powershell
# Route URL 확인
$routeUrl = oc get route nginx-app -o jsonpath='{.spec.host}'
Write-Host "Application URL: http://$routeUrl" -ForegroundColor Green

# HTTP 요청 테스트
curl "http://$routeUrl"

# Health check
curl "http://$routeUrl/health"

# Readiness check
curl "http://$routeUrl/ready"

# 응답 시간 측정
Measure-Command { curl "http://$routeUrl" }
```

### 4. 웹 브라우저에서 확인

```powershell
# Route URL 확인
oc get route nginx-app

# 브라우저에서 자동으로 열기
$route = oc get route nginx-app -o jsonpath='{.spec.host}'
Start-Process "http://$route"

# 또는 CRC 웹 콘솔에서 확인
crc console
# Topology → nginx-app → Route 아이콘 클릭
```

**확인할 페이지:**
- 메인 페이지: `http://nginx-app-nginx-demo.apps-crc.testing`
- Health check: `http://nginx-app-nginx-demo.apps-crc.testing/health`
- Readiness: `http://nginx-app-nginx-demo.apps-crc.testing/ready`
- 404 테스트: `http://nginx-app-nginx-demo.apps-crc.testing/notfound`

### 5. Pod 내부 확인

```powershell
# Pod 이름 확인
$podName = oc get pods -l app=nginx-app -o jsonpath='{.items[0].metadata.name}'
Write-Host "Pod Name: $podName"

# Pod 내부 접속 (interactive shell)
oc rsh $podName

# 컨테이너 내부에서 테스트 (접속 후)
# wget -O- http://localhost:8080/health
# ls -la /usr/share/nginx/html
# cat /etc/nginx/nginx.conf
# exit

# 원격 명령 실행 (접속 없이)
oc exec $podName -- curl http://localhost:8080/health
oc exec $podName -- ls -la /usr/share/nginx/html
oc exec $podName -- cat /etc/nginx/nginx.conf
```

### 6. CRC 웹 콘솔에서 확인

```powershell
# 웹 콘솔 열기
crc console
```

**웹 콘솔에서 확인할 내용:**

1. **Topology 뷰**
   - Developer → Topology
   - 애플리케이션 상태 시각화
   - Pod, Service, Route 확인

2. **Pod 상세 정보**
   - Pod 클릭 → Details 탭
   - Status, Restart count, Age 확인

3. **로그 확인**
   - Pod 클릭 → Logs 탭
   - 실시간 로그 스트림

4. **리소스 사용량**
   - Pod 클릭 → Metrics 탭
   - CPU, Memory 사용량 그래프

5. **터미널 접속**
   - Pod 클릭 → Terminal 탭
   - 브라우저에서 직접 shell 접근

6. **이벤트 확인**
   - Pod 클릭 → Events 탭
   - Pod 생성/시작 이벤트 확인

### 7. 배포 확인 체크리스트

- [ ] Pod 상태가 "Running"
- [ ] Deployment READY가 "1/1"
- [ ] Service가 생성됨
- [ ] Route가 생성됨
- [ ] Route URL로 접속 가능
- [ ] /health 엔드포인트 응답 "healthy"
- [ ] /ready 엔드포인트 응답 "ready"
- [ ] 웹 페이지가 정상적으로 표시됨
- [ ] 로그에 에러 없음

---

## 관리 및 운영

### 1. 스케일링

```bash
# 수동 스케일링
oc scale deployment nginx-app --replicas=3

# 현재 레플리카 수 확인
oc get deployment nginx-app

# Pod 목록 확인
oc get pods -l app=nginx-app

# 스케일 다운
oc scale deployment nginx-app --replicas=1
```

### 2. 자동 스케일링 (HPA)

```bash
# HPA 생성 (CPU 기반)
oc autoscale deployment nginx-app \
  --min=2 \
  --max=5 \
  --cpu-percent=70

# 또는 YAML로 생성 (이미 deployment.yaml에 포함)
oc apply -f openshift/deployment.yaml

# HPA 상태 확인
oc get hpa
oc describe hpa nginx-app-hpa

# HPA 동작 확인
oc get hpa nginx-app-hpa --watch
```

### 3. 업데이트 및 롤링 배포

#### 코드 변경 후 재배포 (CRC 로컬 빌드)

**자동화 스크립트 사용 (권장):**

```powershell
# 1. 코드 수정
notepad html\index.html

# 2. 재빌드
.\scripts\rebuild-app.ps1

# 자동으로 롤링 업데이트 진행
```

**수동 명령어:**

```powershell
# 1. 코드 수정
notepad html\index.html

# 2. 프로젝트 디렉토리로 이동
cd C:\Users\mih\nginx-openshift-demo

# 3. 재빌드
oc start-build nginx-app --from-dir=. --follow

# 4. 자동으로 롤링 업데이트 진행
# Deployment가 새 이미지를 자동으로 감지하고 업데이트

# 5. 롤아웃 상태 확인
oc rollout status deployment/nginx-app

# 6. Pod 상태 확인 (새 Pod가 생성되고 이전 Pod가 종료됨)
oc get pods -w
```

#### GitHub 저장소 사용 시

```powershell
# 1. 코드 수정 및 커밋
git add .
git commit -m "Update application"
git push origin main

# 2. OpenShift에서 새 빌드 시작
oc start-build nginx-app --follow

# 3. 롤아웃 상태 확인
oc rollout status deployment/nginx-app
```

#### 롤아웃 관리

```powershell
# 롤아웃 상태 확인
oc rollout status deployment/nginx-app

# 롤아웃 히스토리 확인
oc rollout history deployment/nginx-app

# 특정 리비전 상세 정보
oc rollout history deployment/nginx-app --revision=2

# 롤아웃 일시 중지 (업데이트 중단)
oc rollout pause deployment/nginx-app

# 롤아웃 재개
oc rollout resume deployment/nginx-app
```

#### 롤백

```powershell
# 이전 버전으로 롤백
oc rollout undo deployment/nginx-app

# 특정 리비전으로 롤백
oc rollout undo deployment/nginx-app --to-revision=2

# 롤백 상태 확인
oc rollout status deployment/nginx-app

# 롤백 후 Pod 확인
oc get pods -w
```

### 4. ConfigMap 업데이트

```powershell
# ConfigMap 수정
oc edit configmap nginx-config

# 또는 파일에서 업데이트
oc apply -f openshift/configmap.yaml

# Pod 재시작 (ConfigMap 변경 사항 적용)
oc rollout restart deployment/nginx-app

# 재시작 상태 확인
oc rollout status deployment/nginx-app
```

### 5. 리소스 제한 수정

```bash
# CPU/Memory 제한 설정
oc set resources deployment nginx-app \
  --limits=cpu=500m,memory=512Mi \
  --requests=cpu=200m,memory=256Mi

# 현재 리소스 설정 확인
oc describe deployment nginx-app | grep -A 5 "Limits:"
```

### 6. Health Check 설정

```bash
# Liveness probe 설정
oc set probe deployment/nginx-app \
  --liveness \
  --get-url=http://:8080/health \
  --initial-delay-seconds=10 \
  --period-seconds=10

# Readiness probe 설정
oc set probe deployment/nginx-app \
  --readiness \
  --get-url=http://:8080/ready \
  --initial-delay-seconds=5 \
  --period-seconds=5

# Probe 확인
oc describe deployment nginx-app | grep -A 10 "Liveness:"
```

### 7. 환경 변수 관리

```bash
# 환경 변수 추가
oc set env deployment/nginx-app \
  APP_NAME="Nginx Demo" \
  ENVIRONMENT="production"

# ConfigMap에서 환경 변수 로드
oc set env deployment/nginx-app \
  --from=configmap/nginx-app-config

# 환경 변수 확인
oc set env deployment/nginx-app --list

# 환경 변수 삭제
oc set env deployment/nginx-app APP_NAME-
```

---

## 모니터링

### 1. 리소스 사용량 모니터링

```bash
# Node 리소스 사용량
oc adm top nodes

# Pod 리소스 사용량
oc adm top pods

# 특정 Pod의 리소스 사용량
oc adm top pod <pod-name>

# 프로젝트 내 모든 Pod 사용량
oc adm top pods -n nginx-demo
```

### 2. 이벤트 모니터링

```bash
# 모든 이벤트 확인
oc get events

# 시간순 정렬
oc get events --sort-by='.lastTimestamp'

# 특정 Pod 이벤트
oc get events --field-selector involvedObject.name=<pod-name>

# Warning 이벤트만
oc get events --field-selector type=Warning

# 실시간 모니터링
oc get events --watch
```

### 3. 로그 수집 및 분석

```bash
# 모든 Pod 로그
oc logs -l app=nginx-app --all-containers=true

# 최근 로그 (tail)
oc logs -l app=nginx-app --tail=100

# 특정 시간 이후 로그
oc logs -l app=nginx-app --since=1h

# 로그를 파일로 저장
oc logs deployment/nginx-app > nginx-app.log
```

### 4. 웹 콘솔에서 모니터링

1. **Developer Perspective → Topology**
   - 애플리케이션 시각화 및 상태 확인

2. **Observe → Metrics**
   - CPU, Memory, Network 사용량 그래프

3. **Observe → Events**
   - 실시간 이벤트 스트림

4. **Observe → Logs**
   - Pod 로그 통합 뷰

---

## 트러블슈팅

### 문제 1: Pod가 시작되지 않음 (ImagePullBackOff)

**증상:**
```bash
oc get pods
# NAME                        READY   STATUS             RESTARTS   AGE
# nginx-app-xxx              0/1     ImagePullBackOff   0          2m
```

**해결:**
```bash
# 1. Pod 상세 정보 확인
oc describe pod <pod-name>

# 2. 이미지 이름 확인
oc get deployment nginx-app -o yaml | grep image:

# 3. ImageStream 확인
oc get imagestream

# 4. 필요시 이미지 재빌드
oc start-build nginx-app --follow
```

### 문제 2: Pod가 시작되지 않음 (CrashLoopBackOff)

**증상:**
```bash
oc get pods
# NAME                        READY   STATUS              RESTARTS   AGE
# nginx-app-xxx              0/1     CrashLoopBackOff    3          2m
```

**해결:**
```bash
# 1. Pod 로그 확인
oc logs <pod-name>

# 2. 이전 컨테이너 로그 확인
oc logs <pod-name> --previous

# 3. 이벤트 확인
oc get events --field-selector involvedObject.name=<pod-name>

# 4. Pod 상세 정보
oc describe pod <pod-name>

# 5. 일반적인 원인:
# - 권한 문제: SecurityContext 확인
# - 포트 문제: nginx.conf에서 8080 포트 사용 확인
# - 파일 권한: /tmp 디렉토리 쓰기 권한 확인
```

### 문제 3: Route를 통한 접근 불가

**증상:**
```bash
curl http://<route-url>
# curl: (7) Failed to connect to <route-url>
```

**해결:**
```bash
# 1. Route 확인
oc get route nginx-app
oc describe route nginx-app

# 2. Service 확인
oc get service nginx-app
oc describe service nginx-app

# 3. Endpoints 확인 (Service와 Pod 연결)
oc get endpoints nginx-app

# 4. Pod 상태 확인
oc get pods -l app=nginx-app

# 5. Service selector 확인
oc get service nginx-app -o yaml | grep -A 3 selector:

# 6. Pod labels 확인
oc get pods --show-labels

# 7. 포트 포워딩으로 직접 테스트
oc port-forward <pod-name> 8080:8080
# 브라우저에서 http://localhost:8080 접속
```

### 문제 4: 빌드 실패

**증상:**
```bash
oc get builds
# NAME              TYPE     FROM          STATUS    STARTED         DURATION
# nginx-app-1       Docker   Git@main      Failed    3 minutes ago   1m23s
```

**해결:**
```bash
# 1. 빌드 로그 확인
oc logs build/nginx-app-1

# 2. BuildConfig 확인
oc describe bc/nginx-app

# 3. Git 저장소 접근 확인
# Private 저장소의 경우 인증 필요

# 4. Dockerfile 문법 확인
# 로컬에서 docker build 테스트

# 5. 빌드 재시작
oc start-build nginx-app --follow
```

### 문제 5: Health Check 실패

**증상:**
```bash
oc get pods
# NAME                        READY   STATUS    RESTARTS   AGE
# nginx-app-xxx              0/1     Running   5          5m
```

**해결:**
```bash
# 1. Pod 이벤트 확인
oc describe pod <pod-name> | grep -A 10 Events:

# 2. Health check 엔드포인트 테스트
oc exec <pod-name> -- curl http://localhost:8080/health

# 3. Liveness/Readiness probe 설정 확인
oc describe pod <pod-name> | grep -A 10 "Liveness:"

# 4. Probe 설정 수정
oc set probe deployment/nginx-app \
  --liveness \
  --get-url=http://:8080/health \
  --initial-delay-seconds=30 \
  --period-seconds=10 \
  --failure-threshold=5
```

### 문제 6: Permission Denied 오류

**증상:**
```bash
# 로그에서 permission denied 오류 발생
oc logs <pod-name>
# nginx: [emerg] open() "/var/log/nginx/error.log" failed (13: Permission denied)
```

**해결:**
```bash
# 1. SecurityContext 확인
oc get deployment nginx-app -o yaml | grep -A 10 securityContext:

# 2. Dockerfile에서 권한 설정 확인
# /tmp, /var/log/nginx 등 필요한 디렉토리에 그룹 쓰기 권한 필요

# 3. 임시 디렉토리를 /tmp로 변경
# nginx.conf에서:
# error_log /tmp/error.log;
# pid /tmp/nginx.pid;
```

### 문제 7: 메모리 부족 (OOMKilled)

**증상:**
```bash
oc get pods
# NAME                        READY   STATUS      RESTARTS   AGE
# nginx-app-xxx              0/1     OOMKilled   1          2m
```

**해결:**
```bash
# 1. Pod 상세 정보 확인
oc describe pod <pod-name> | grep -A 5 "Last State:"

# 2. 리소스 제한 확인
oc describe deployment nginx-app | grep -A 5 "Limits:"

# 3. 메모리 제한 증가
oc set resources deployment nginx-app \
  --limits=memory=512Mi \
  --requests=memory=256Mi

# 4. 메모리 사용량 모니터링
oc adm top pods -l app=nginx-app
```

### 유용한 디버깅 명령어

```bash
# Pod 디버깅 (임시 디버그 컨테이너 생성)
oc debug <pod-name>

# 포트 포워딩으로 로컬 테스트
oc port-forward <pod-name> 8080:8080

# 리소스 상세 정보 (JSON)
oc get pod <pod-name> -o json

# 리소스 상세 정보 (YAML)
oc get pod <pod-name> -o yaml

# 실시간 리소스 모니터링
watch oc get pods

# 네트워크 연결 테스트
oc run -it --rm debug --image=busybox --restart=Never -- sh
# 컨테이너 내부에서:
# wget -O- http://nginx-app:8080

# DNS 확인
oc run -it --rm debug --image=busybox --restart=Never -- nslookup nginx-app
```

---

## 정리 및 삭제

### 개별 리소스 삭제

```bash
# Route 삭제
oc delete route nginx-app nginx-app-secure

# Service 삭제
oc delete service nginx-app

# Deployment 삭제
oc delete deployment nginx-app

# BuildConfig 삭제
oc delete bc nginx-app

# ImageStream 삭제
oc delete is nginx-app

# ConfigMap 삭제
oc delete configmap nginx-config nginx-app-config

# HPA 삭제
oc delete hpa nginx-app-hpa
```

### 라벨로 일괄 삭제

```bash
# app=nginx-app 라벨을 가진 모든 리소스 삭제
oc delete all -l app=nginx-app

# ConfigMap도 함께 삭제
oc delete all,configmap -l app=nginx-app
```

### 프로젝트 전체 삭제

```bash
# 프로젝트 및 모든 리소스 삭제
oc delete project nginx-demo

# 삭제 확인
oc get project nginx-demo
# Error from server (NotFound): projects.project.openshift.io "nginx-demo" not found
```

---

## 보안 고려사항

### 1. Security Context Constraints (SCC)

```bash
# 현재 SCC 확인
oc get scc

# Deployment가 사용하는 SCC 확인
oc get pod <pod-name> -o yaml | grep "openshift.io/scc"

# ServiceAccount에 할당된 SCC 확인
oc describe sa default
```

### 2. 네트워크 정책

```bash
# 네트워크 정책 생성 (예: 특정 namespace만 접근 허용)
cat <<EOF | oc apply -f -
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: nginx-app-netpol
spec:
  podSelector:
    matchLabels:
      app: nginx-app
  policyTypes:
  - Ingress
  ingress:
  - from:
    - namespaceSelector:
        matchLabels:
          name: nginx-demo
    ports:
    - protocol: TCP
      port: 8080
EOF

# 네트워크 정책 확인
oc get networkpolicy
```

### 3. TLS/SSL 설정

```bash
# 자체 TLS 인증서를 사용한 Route 생성
oc create route edge nginx-app-tls \
  --service=nginx-app \
  --cert=path/to/tls.crt \
  --key=path/to/tls.key \
  --ca-cert=path/to/ca.crt
```

---

## 추가 팁 및 모범 사례

### 1. 라벨 및 애너테이션 활용

```bash
# 라벨 추가
oc label deployment nginx-app version=v1.0

# 애너테이션 추가
oc annotate deployment nginx-app description="Production Nginx server"

# 라벨로 리소스 필터링
oc get all -l app=nginx-app
oc get pods -l version=v1.0
```

### 2. Dry-run으로 사전 확인

```bash
# YAML 생성 (실제 적용 안함)
oc create deployment nginx-test --image=nginx:latest --dry-run=client -o yaml

# 적용 전 검증
oc apply -f openshift/deployment.yaml --dry-run=server
```

### 3. 리소스 quotas 확인

```bash
# 프로젝트 리소스 quota 확인
oc get resourcequota

# Limit ranges 확인
oc get limitrange

# 현재 사용량 확인
oc describe quota
```

### 4. 백업 및 복원

```bash
# 모든 리소스를 YAML로 백업
oc get all -o yaml > backup-all.yaml

# 특정 리소스 백업
oc get deployment nginx-app -o yaml > backup-deployment.yaml

# 복원
oc apply -f backup-deployment.yaml
```

### 5. 템플릿 사용

```bash
# 템플릿 생성
oc create -f https://raw.githubusercontent.com/openshift/origin/master/examples/quickstarts/nginx-quickstart-template.json

# 템플릿에서 애플리케이션 생성
oc process -f template.yaml | oc apply -f -
```

---

## CRC 특화 팁

### 1. CRC 리소스 관리

```powershell
# CRC 리소스 설정 확인
crc config view

# CPU/Memory 조정 (CRC 재시작 필요)
crc config set cpus 6
crc config set memory 12288

# 변경사항 적용
crc stop
crc start
```

### 2. 개발 워크플로우 최적화

```powershell
# 빠른 개발 사이클
# 1. 코드 수정
notepad html\index.html

# 2. 즉시 재빌드 (2-3분)
.\scripts\rebuild-app.ps1

# 3. 브라우저 새로고침
# 자동으로 새 버전 반영
```

### 3. CRC 디스크 공간 정리

```powershell
# 사용하지 않는 이미지 정리
oc adm prune images --confirm

# 완료된 빌드 정리
oc delete builds --field-selector status=Complete

# Pod 로그 정리 (수동)
oc delete pods --field-selector status.phase=Succeeded
```

### 4. DNS 문제 해결

```powershell
# CRC IP 확인
crc ip

# hosts 파일 확인
notepad C:\Windows\System32\drivers\etc\hosts

# DNS 캐시 초기화
ipconfig /flushdns

# Route 테스트
ping nginx-app-nginx-demo.apps-crc.testing
curl http://nginx-app-nginx-demo.apps-crc.testing
```

### 5. CRC 성능 모니터링

```powershell
# CRC VM 상태
crc status

# OpenShift 리소스 사용량
oc adm top nodes
oc adm top pods

# 특정 프로젝트 리소스
oc adm top pods -n nginx-demo
```

---

## 참고 자료

### CRC 관련
- [CRC 공식 문서](https://crc.dev/crc/)
- [Red Hat OpenShift Local](https://developers.redhat.com/products/openshift-local/overview)
- [CRC GitHub](https://github.com/crc-org/crc)
- [CRC_SETUP_GUIDE.md](./CRC_SETUP_GUIDE.md) - **이 프로젝트**

### OpenShift 관련
- [OpenShift Documentation](https://docs.openshift.com/)
- [OpenShift CLI Reference](https://docs.openshift.com/container-platform/latest/cli_reference/openshift_cli/getting-started-cli.html)
- [OpenShift Interactive Learning Portal](https://learn.openshift.com/)

### 기타
- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [Nginx Documentation](https://nginx.org/en/docs/)
- [OPENSHIFT_COMMANDS_REFERENCE.md](./OPENSHIFT_COMMANDS_REFERENCE.md) - **이 프로젝트**

---

## 문의 및 지원

### CRC 환경

문제가 발생하거나 질문이 있으시면:

1. **CRC 도움말**: `crc help`
2. **OpenShift CLI 도움말**: `oc help`
3. **CRC 웹 콘솔**: `crc console` (시각적 인터페이스)
4. **로그 확인**: `crc logs`
5. **CRC 커뮤니티**: [GitHub Issues](https://github.com/crc-org/crc/issues)

### 이 프로젝트

- [QUICK_START.md](./QUICK_START.md) - 빠른 시작 가이드
- [CRC_SETUP_GUIDE.md](./CRC_SETUP_GUIDE.md) - CRC 설치 가이드
- [scripts/README.md](./scripts/README.md) - PowerShell 스크립트 가이드

---

## CRC 환경 체크리스트

배포 전 확인사항:

### 시스템
- [ ] Windows 10/11 64-bit
- [ ] Hyper-V 활성화
- [ ] 최소 9GB RAM 가용
- [ ] 35GB+ 디스크 여유 공간

### CRC 상태
- [ ] `crc status` = Running
- [ ] `crc ip` 응답 정상
- [ ] DNS 작동 (`ping api.crc.testing`)
- [ ] 웹 콘솔 접속 가능 (`crc console`)

### OpenShift
- [ ] `oc whoami` 정상 응답
- [ ] `oc get nodes` 정상 응답
- [ ] 프로젝트 생성 가능

모든 항목이 확인되었다면 배포를 시작하세요! 🚀
