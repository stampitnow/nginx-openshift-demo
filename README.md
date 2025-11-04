# OpenShift Nginx 샘플 앱 배포 가이드

이 프로젝트는 CodeReady Containers (CRC) 환경의 OpenShift에 Nginx 기반 정적 웹사이트를 배포하는 샘플 애플리케이션입니다.

## 프로젝트 구조

```
nginx-openshift-demo/
├── README.md                          # 프로젝트 개요
├── QUICK_START.md                     # 빠른 시작 가이드 (CRC 환경)
├── CRC_SETUP_GUIDE.md                 # CRC 설치 및 설정 완전 가이드
├── DEPLOYMENT_GUIDE.md                # 상세 배포 가이드
├── OPENSHIFT_COMMANDS_REFERENCE.md    # OpenShift 명령어 참조
├── Dockerfile                         # 컨테이너 이미지 빌드 파일
├── nginx.conf                         # Nginx 설정 (OpenShift 최적화)
├── .gitignore                         # Git 무시 파일
├── html/                              # 웹 컨텐츠
│   ├── index.html                     # 메인 페이지
│   ├── 404.html                       # 404 에러 페이지
│   └── 50x.html                       # 서버 에러 페이지
├── openshift/                         # OpenShift 배포 매니페스트
│   ├── deployment.yaml                # Deployment 및 HPA
│   ├── service.yaml                   # Service
│   ├── route.yaml                     # Route (HTTP/HTTPS)
│   ├── configmap.yaml                 # ConfigMap
│   └── buildconfig.yaml               # BuildConfig 및 ImageStream
└── scripts/                           # PowerShell 자동화 스크립트
    ├── README.md                      # 스크립트 사용 가이드
    ├── start-crc.ps1                  # CRC 시작 및 로그인
    ├── deploy-app.ps1                 # 애플리케이션 배포
    ├── rebuild-app.ps1                # 애플리케이션 재빌드
    └── cleanup.ps1                    # 애플리케이션 정리
```

## 사전 요구사항

- **Windows PC**
- **CodeReady Containers (CRC)** 설치 및 실행 중
- **OpenShift CLI (oc)** 설치
- **Git for Windows** 설치
- **Podman Desktop** (선택사항, 로컬 테스트용)

## 빠른 시작

> 📘 **CRC 설치가 처음이신가요?** [CRC_SETUP_GUIDE.md](./CRC_SETUP_GUIDE.md) 문서를 먼저 확인하세요!

### 방법 A: 자동화 스크립트 사용 (권장) ⚡

```powershell
# 1. CRC 시작 및 로그인
.\scripts\start-crc.ps1

# 2. 애플리케이션 배포
.\scripts\deploy-app.ps1

# 완료! 브라우저에서 애플리케이션 확인
```

### 방법 B: 수동 명령어 사용

#### 1. CRC 시작 및 로그인

```powershell
# CRC 시작 (PowerShell)
crc start

# CRC 상태 확인
crc status

# oc CLI로 로그인 (developer 계정)
oc login -u developer -p developer https://api.crc.testing:6443

# 현재 사용자 확인
oc whoami
```

#### 2. 프로젝트 생성 및 배포

```powershell
# 프로젝트 생성
oc new-project nginx-demo

# 프로젝트 디렉토리로 이동
cd C:\Users\mih\nginx-openshift-demo

# Binary BuildConfig 생성
oc new-build --name=nginx-app --binary --strategy=docker

# 로컬 소스로 빌드
oc start-build nginx-app --from-dir=. --follow

# Deployment 생성
oc new-app nginx-app --name=nginx-app

# Route 생성 (외부 접근)
oc expose service nginx-app

# Route URL 확인 및 브라우저에서 열기
$route = oc get route nginx-app -o jsonpath='{.spec.host}'
Start-Process "http://$route"
```

## 문서 가이드

프로젝트에는 다음과 같은 상세 문서가 포함되어 있습니다:

### 📘 [QUICK_START.md](./QUICK_START.md)
- **5분 빠른 시작 가이드** (CRC 환경 특화)
- 3가지 배포 방법 소개
- 트러블슈팅 팁
- PowerShell 프로필 설정

### 📘 [CRC_SETUP_GUIDE.md](./CRC_SETUP_GUIDE.md)
- **CRC 설치 및 설정 완전 가이드**
- 시스템 요구사항
- 단계별 설치 방법
- 네트워크 및 방화벽 설정
- 상세 트러블슈팅 (8가지 문제 해결)
- 성능 최적화 팁

### 📘 [DEPLOYMENT_GUIDE.md](./DEPLOYMENT_GUIDE.md)
- **상세 배포 가이드**
- 로컬 테스트 방법
- GitHub 저장소 설정
- 다양한 배포 방법
- 관리 및 운영 명령어
- 모니터링 및 로깅

### 📘 [OPENSHIFT_COMMANDS_REFERENCE.md](./OPENSHIFT_COMMANDS_REFERENCE.md)
- **OpenShift CLI 명령어 참조**
- 카테고리별 명령어 정리
- 실전 예제 포함
- 단축키 및 별칭 설정

### 📘 [scripts/README.md](./scripts/README.md)
- **PowerShell 스크립트 가이드**
- 4가지 자동화 스크립트 설명
- 전체 워크플로우 예제
- 실행 정책 설정 방법

## 주요 OpenShift 명령어

### 프로젝트 관리

```bash
# 프로젝트 목록 보기
oc projects

# 현재 프로젝트 확인
oc project

# 프로젝트 전환
oc project <project-name>

# 프로젝트 삭제
oc delete project <project-name>
```

### 애플리케이션 관리

```bash
# 모든 리소스 확인
oc get all

# Pod 목록 및 상태
oc get pods
oc get pods -w  # watch mode

# Pod 로그 확인
oc logs <pod-name>
oc logs -f <pod-name>  # follow mode
oc logs <pod-name> -c <container-name>  # 특정 컨테이너

# Pod 상세 정보
oc describe pod <pod-name>

# Pod 내부 접속
oc rsh <pod-name>
oc exec <pod-name> -- <command>
```

### 배포 관리

```bash
# Deployment 확인
oc get deployment
oc describe deployment <deployment-name>

# 스케일링
oc scale deployment nginx-app --replicas=3

# 롤링 업데이트
oc set image deployment/nginx-app nginx=nginx:1.25

# 롤백
oc rollout undo deployment/nginx-app
oc rollout history deployment/nginx-app
oc rollout status deployment/nginx-app
```

### 서비스 및 라우트

```bash
# Service 확인
oc get svc
oc describe svc <service-name>

# Route 확인
oc get route
oc describe route <route-name>

# Service 노출
oc expose svc/<service-name>
```

### 빌드 관리

```bash
# BuildConfig 확인
oc get bc

# 빌드 시작
oc start-build <buildconfig-name>

# 빌드 로그 확인
oc logs -f bc/<buildconfig-name>

# 빌드 취소
oc cancel-build <build-name>
```

### ConfigMap 및 Secret

```bash
# ConfigMap 생성
oc create configmap <name> --from-file=<path>
oc create configmap <name> --from-literal=key=value

# Secret 생성
oc create secret generic <name> --from-file=<path>
oc create secret generic <name> --from-literal=key=value

# 확인
oc get configmap
oc get secret
oc describe configmap <name>
```

### 리소스 모니터링

```bash
# 리소스 사용량
oc adm top nodes
oc adm top pods

# 이벤트 확인
oc get events
oc get events --sort-by='.lastTimestamp'
```

### 디버깅

```bash
# Pod 디버깅
oc debug <pod-name>

# 포트 포워딩 (로컬 테스트)
oc port-forward <pod-name> 8080:8080

# 리소스 편집
oc edit deployment <deployment-name>
oc edit svc <service-name>
```

## 업데이트 및 관리

### 애플리케이션 업데이트

```bash
# 코드 변경 후 새 빌드 시작
git add .
git commit -m "Update application"
git push origin main

# OpenShift에서 새 빌드 트리거
oc start-build nginx-app --follow

# 또는 webhook 설정으로 자동 빌드
oc describe bc/nginx-app | grep webhook
```

### Health Check 설정

```bash
# Liveness probe 추가
oc set probe deployment/nginx-app \
  --liveness \
  --get-url=http://:8080/

# Readiness probe 추가
oc set probe deployment/nginx-app \
  --readiness \
  --get-url=http://:8080/
```

### 리소스 제한 설정

```bash
# CPU/Memory 제한 설정
oc set resources deployment nginx-app \
  --limits=cpu=200m,memory=256Mi \
  --requests=cpu=100m,memory=128Mi
```

## 모니터링 및 로깅

```bash
# 실시간 로그 확인
oc logs -f deployment/nginx-app

# 여러 Pod의 로그 확인
oc logs -l app=nginx-app --all-containers=true

# 이전 컨테이너 로그
oc logs <pod-name> --previous
```

## 정리

```bash
# 개별 리소스 삭제
oc delete deployment nginx-app
oc delete service nginx-app
oc delete route nginx-app

# 라벨로 일괄 삭제
oc delete all -l app=nginx-app

# 전체 프로젝트 삭제
oc delete project nginx-demo
```

## 트러블슈팅

### Pod가 시작되지 않는 경우

```bash
# Pod 상태 확인
oc get pods
oc describe pod <pod-name>
oc logs <pod-name>

# 이벤트 확인
oc get events --sort-by='.lastTimestamp'
```

### 이미지 Pull 실패

```bash
# ImagePullSecret 생성
oc create secret docker-registry <secret-name> \
  --docker-server=<registry-url> \
  --docker-username=<username> \
  --docker-password=<password>

# Deployment에 연결
oc secrets link default <secret-name> --for=pull
```

### 네트워크 접근 문제

```bash
# Service 확인
oc get svc
oc get endpoints

# Route 확인
oc get route
curl <route-url>
```

## 보안 고려사항

```bash
# Security Context Constraints (SCC) 확인
oc get scc
oc describe scc restricted

# ServiceAccount 확인
oc get sa
oc describe sa default
```

## 추가 리소스

- [OpenShift 공식 문서](https://docs.openshift.com/)
- [OpenShift CLI 참조](https://docs.openshift.com/container-platform/latest/cli_reference/openshift_cli/getting-started-cli.html)
- [Nginx 공식 문서](https://nginx.org/en/docs/)

## 라이선스

MIT License
