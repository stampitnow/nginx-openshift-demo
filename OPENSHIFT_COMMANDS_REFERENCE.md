# OpenShift 명령어 참조 가이드

OpenShift CLI (oc)의 주요 명령어를 카테고리별로 정리한 빠른 참조 가이드입니다.

## 목차

- [기본 명령어](#기본-명령어)
- [프로젝트 관리](#프로젝트-관리)
- [애플리케이션 배포](#애플리케이션-배포)
- [Pod 관리](#pod-관리)
- [Deployment 관리](#deployment-관리)
- [Service 및 Route](#service-및-route)
- [빌드 관리](#빌드-관리)
- [이미지 관리](#이미지-관리)
- [ConfigMap 및 Secret](#configmap-및-secret)
- [스케일링](#스케일링)
- [로그 및 모니터링](#로그-및-모니터링)
- [디버깅](#디버깅)
- [리소스 관리](#리소스-관리)
- [보안 및 권한](#보안-및-권한)
- [네트워크](#네트워크)
- [스토리지](#스토리지)
- [고급 명령어](#고급-명령어)

---

## 기본 명령어

### 로그인 및 인증

```bash
# 로그인
oc login <cluster-url>
oc login <cluster-url> -u <username> -p <password>
oc login --token=<token> --server=<cluster-url>

# 현재 사용자 확인
oc whoami

# 로그인 토큰 확인
oc whoami -t

# 로그아웃
oc logout

# 현재 컨텍스트 확인
oc config current-context

# 사용 가능한 컨텍스트 목록
oc config get-contexts

# 컨텍스트 전환
oc config use-context <context-name>
```

### 버전 및 상태

```bash
# OpenShift CLI 버전
oc version

# 클러스터 정보
oc cluster-info

# API 리소스 목록
oc api-resources

# API 버전 목록
oc api-versions

# 클러스터 상태
oc get clusterversion
oc get clusteroperators
```

### 도움말

```bash
# 전체 명령어 도움말
oc help

# 특정 명령어 도움말
oc <command> --help
oc create --help

# 리소스 설명
oc explain pod
oc explain deployment.spec

# 상세 설명 (재귀적)
oc explain pod --recursive
oc explain deployment.spec.template.spec
```

---

## 프로젝트 관리

### 프로젝트 생성 및 선택

```bash
# 프로젝트 목록
oc projects

# 현재 프로젝트 확인
oc project

# 프로젝트 생성
oc new-project <project-name>
oc new-project <project-name> --description="설명" --display-name="표시 이름"

# 프로젝트 전환
oc project <project-name>

# 프로젝트 정보 확인
oc describe project <project-name>

# 프로젝트 상세 정보
oc get project <project-name> -o yaml
```

### 프로젝트 관리

```bash
# 프로젝트 라벨 추가
oc label project <project-name> env=production

# 프로젝트 애너테이션 추가
oc annotate project <project-name> description="프로덕션 환경"

# 프로젝트 삭제
oc delete project <project-name>

# 프로젝트 내 모든 리소스 확인
oc get all -n <project-name>

# 프로젝트 리소스 quota 확인
oc get resourcequota -n <project-name>
oc describe quota -n <project-name>
```

---

## 애플리케이션 배포

### oc new-app 사용

```bash
# Git 저장소에서 배포
oc new-app https://github.com/user/repo.git
oc new-app https://github.com/user/repo.git --name=myapp
oc new-app https://github.com/user/repo.git#branch --name=myapp

# Dockerfile 전략 지정
oc new-app https://github.com/user/repo.git --strategy=docker

# Source-to-Image (S2I) 전략
oc new-app https://github.com/user/repo.git --strategy=source

# Docker 이미지에서 배포
oc new-app nginx:latest --name=nginx
oc new-app docker.io/nginx:1.25 --name=nginx

# 로컬 디렉토리에서 배포
oc new-app . --name=myapp

# 환경 변수 지정
oc new-app nginx:latest -e DB_HOST=mysql -e DB_PORT=3306

# 라벨 추가
oc new-app nginx:latest -l app=nginx,tier=frontend

# 포트 지정
oc new-app nginx:latest --name=nginx -p 8080:80
```

### YAML/JSON 파일 사용

```bash
# 리소스 생성
oc create -f <file.yaml>
oc create -f <directory>/
oc create -f <url>

# 리소스 적용 (생성 또는 업데이트)
oc apply -f <file.yaml>
oc apply -f <directory>/

# 리소스 교체
oc replace -f <file.yaml>

# 리소스 삭제
oc delete -f <file.yaml>

# Dry-run (실제 적용 안함)
oc create -f <file.yaml> --dry-run=client
oc apply -f <file.yaml> --dry-run=server

# YAML 생성 (파일로 저장)
oc create deployment nginx --image=nginx:latest --dry-run=client -o yaml > deployment.yaml
```

---

## Pod 관리

### Pod 조회

```bash
# Pod 목록
oc get pods
oc get pods -o wide
oc get pods --all-namespaces
oc get pods -n <namespace>

# 라벨로 필터링
oc get pods -l app=nginx
oc get pods -l 'environment in (production, staging)'
oc get pods -l app=nginx,tier=frontend

# 상태별 필터링
oc get pods --field-selector status.phase=Running
oc get pods --field-selector status.phase=Failed

# 정렬
oc get pods --sort-by=.metadata.creationTimestamp
oc get pods --sort-by=.status.startTime

# 실시간 모니터링
oc get pods -w
oc get pods --watch

# 출력 형식
oc get pods -o yaml
oc get pods -o json
oc get pods -o wide
oc get pods -o name
oc get pods -o jsonpath='{.items[*].metadata.name}'

# 라벨 표시
oc get pods --show-labels
```

### Pod 상세 정보

```bash
# Pod 상세 정보
oc describe pod <pod-name>
oc describe pod/<pod-name>

# YAML 형식으로 출력
oc get pod <pod-name> -o yaml

# JSON 형식으로 출력
oc get pod <pod-name> -o json

# 특정 필드 추출
oc get pod <pod-name> -o jsonpath='{.status.phase}'
oc get pod <pod-name> -o jsonpath='{.spec.containers[*].name}'
```

### Pod 생성 및 삭제

```bash
# Pod 직접 생성 (권장하지 않음, Deployment 사용 권장)
oc run nginx --image=nginx:latest
oc run nginx --image=nginx:latest --port=8080
oc run nginx --image=nginx:latest --env="KEY=value"

# 임시 Pod 생성 (종료 후 자동 삭제)
oc run -it --rm debug --image=busybox --restart=Never -- sh

# Pod 삭제
oc delete pod <pod-name>
oc delete pod/<pod-name>

# 라벨로 삭제
oc delete pods -l app=nginx

# 모든 Pod 삭제
oc delete pods --all

# 강제 삭제 (권장하지 않음)
oc delete pod <pod-name> --force --grace-period=0
```

### Pod 접속 및 명령 실행

```bash
# Pod 내부 접속 (interactive shell)
oc rsh <pod-name>
oc rsh <pod-name> -c <container-name>

# 명령 실행
oc exec <pod-name> -- <command>
oc exec <pod-name> -- ls -la /app
oc exec <pod-name> -- env

# Interactive 명령 실행
oc exec -it <pod-name> -- bash
oc exec -it <pod-name> -- sh

# 특정 컨테이너에서 명령 실행
oc exec <pod-name> -c <container-name> -- <command>

# 파일 복사
oc cp <pod-name>:/path/to/file ./local-file
oc cp ./local-file <pod-name>:/path/to/file
oc cp <pod-name>:/path/to/file ./local-file -c <container-name>
```

---

## Deployment 관리

### Deployment 조회

```bash
# Deployment 목록
oc get deployments
oc get deploy
oc get deployment/<name>

# 상세 정보
oc describe deployment <name>

# YAML 출력
oc get deployment <name> -o yaml

# 롤아웃 상태
oc rollout status deployment/<name>

# 롤아웃 히스토리
oc rollout history deployment/<name>

# 특정 리비전 확인
oc rollout history deployment/<name> --revision=2
```

### Deployment 생성 및 수정

```bash
# Deployment 생성
oc create deployment nginx --image=nginx:latest
oc create deployment nginx --image=nginx:latest --replicas=3
oc create deployment nginx --image=nginx:latest --port=8080

# YAML 생성
oc create deployment nginx --image=nginx:latest --dry-run=client -o yaml > deployment.yaml

# Deployment 편집
oc edit deployment <name>

# 이미지 업데이트
oc set image deployment/<name> <container-name>=<new-image>
oc set image deployment/nginx nginx=nginx:1.25

# 환경 변수 설정
oc set env deployment/<name> KEY=value
oc set env deployment/<name> --from=configmap/<configmap-name>
oc set env deployment/<name> --from=secret/<secret-name>

# 리소스 제한 설정
oc set resources deployment/<name> \
  --limits=cpu=200m,memory=256Mi \
  --requests=cpu=100m,memory=128Mi

# 레이블 추가
oc label deployment <name> version=v1

# 애너테이션 추가
oc annotate deployment <name> description="Production deployment"
```

### Deployment 롤아웃 관리

```bash
# 롤아웃 재시작
oc rollout restart deployment/<name>

# 롤아웃 일시 중지
oc rollout pause deployment/<name>

# 롤아웃 재개
oc rollout resume deployment/<name>

# 롤백 (이전 버전으로)
oc rollout undo deployment/<name>

# 특정 리비전으로 롤백
oc rollout undo deployment/<name> --to-revision=2

# 롤아웃 상태 확인
oc rollout status deployment/<name>
oc rollout status deployment/<name> --watch
```

### Deployment 삭제

```bash
# Deployment 삭제
oc delete deployment <name>
oc delete deployment/<name>

# 라벨로 삭제
oc delete deployments -l app=nginx

# Deployment와 관련 리소스 모두 삭제
oc delete all -l app=nginx
```

---

## Service 및 Route

### Service 관리

```bash
# Service 목록
oc get services
oc get svc

# Service 상세 정보
oc describe service <name>
oc describe svc/<name>

# Service 생성
oc create service clusterip <name> --tcp=8080:8080
oc create service nodeport <name> --tcp=8080:8080
oc create service loadbalancer <name> --tcp=8080:8080

# Deployment에서 Service 노출
oc expose deployment/<name>
oc expose deployment/<name> --port=8080 --target-port=8080
oc expose deployment/<name> --type=LoadBalancer

# Service 편집
oc edit service <name>

# Service 삭제
oc delete service <name>
oc delete svc/<name>

# Endpoints 확인
oc get endpoints
oc get endpoints <service-name>
oc describe endpoints <service-name>
```

### Route 관리

```bash
# Route 목록
oc get routes
oc get route

# Route 상세 정보
oc describe route <name>

# Service에서 Route 생성
oc expose service/<name>
oc expose svc/<name>

# 호스트 이름 지정
oc expose service/<name> --hostname=www.example.com

# TLS Edge termination
oc create route edge <name> --service=<service-name>
oc create route edge <name> --service=<service-name> --hostname=www.example.com

# TLS Passthrough
oc create route passthrough <name> --service=<service-name>

# TLS Re-encryption
oc create route reencrypt <name> --service=<service-name>

# 인증서 지정
oc create route edge <name> \
  --service=<service-name> \
  --cert=path/to/cert.pem \
  --key=path/to/key.pem \
  --ca-cert=path/to/ca.pem

# Route 편집
oc edit route <name>

# Route 삭제
oc delete route <name>

# Route URL 확인
oc get route <name> -o jsonpath='{.spec.host}'
```

---

## 빌드 관리

### BuildConfig 조회

```bash
# BuildConfig 목록
oc get buildconfigs
oc get bc

# 빌드 목록
oc get builds

# BuildConfig 상세 정보
oc describe buildconfig <name>
oc describe bc/<name>

# 빌드 상세 정보
oc describe build <build-name>

# 빌드 로그
oc logs build/<build-name>
oc logs -f build/<build-name>
oc logs bc/<name>
```

### 빌드 실행

```bash
# 빌드 시작
oc start-build <buildconfig-name>
oc start-build bc/<name>

# 로그 따라가기
oc start-build <name> --follow
oc start-build <name> -F

# Git 브랜치/태그 지정
oc start-build <name> --commit=<branch>

# 로컬 소스로 빌드 (binary build)
oc start-build <name> --from-dir=.
oc start-build <name> --from-file=./Dockerfile
oc start-build <name> --from-archive=./app.tar.gz

# 환경 변수 지정
oc start-build <name> -e KEY=value

# 빌드 취소
oc cancel-build <build-name>

# BuildConfig의 모든 실행 중인 빌드 취소
oc cancel-build bc/<name>
```

### BuildConfig 관리

```bash
# BuildConfig 생성 (Docker 전략)
oc new-build https://github.com/user/repo.git \
  --name=myapp \
  --strategy=docker

# BuildConfig 생성 (S2I 전략)
oc new-build https://github.com/user/repo.git \
  --name=myapp \
  --image-stream=nodejs:14

# Binary BuildConfig 생성
oc new-build --name=myapp \
  --binary \
  --strategy=docker

# BuildConfig 편집
oc edit buildconfig <name>

# Webhook URL 확인
oc describe bc/<name> | grep -A 1 "Webhook"

# Webhook 트리거
curl -X POST -k <webhook-url>

# BuildConfig 삭제
oc delete buildconfig <name>
oc delete bc/<name>

# 빌드 삭제
oc delete build <build-name>
```

---

## 이미지 관리

### ImageStream 관리

```bash
# ImageStream 목록
oc get imagestreams
oc get is

# ImageStream 상세 정보
oc describe imagestream <name>
oc describe is/<name>

# ImageStreamTag 확인
oc get imagestreamtag

# ImageStream 생성
oc create imagestream <name>

# 외부 이미지 import
oc import-image <name> --from=docker.io/nginx:latest --confirm

# ImageStream 업데이트
oc tag docker.io/nginx:1.25 <name>:latest

# ImageStream 삭제
oc delete imagestream <name>
oc delete is/<name>

# 이미지 정보 확인
oc describe is/<name>
oc get is/<name> -o yaml
```

### Registry 관리

```bash
# Internal registry 접근
oc registry info

# Registry 로그인
docker login -u $(oc whoami) -p $(oc whoami -t) $(oc registry info)

# 이미지 push
docker tag myimage:latest $(oc registry info)/<project>/<name>:latest
docker push $(oc registry info)/<project>/<name>:latest
```

---

## ConfigMap 및 Secret

### ConfigMap 관리

```bash
# ConfigMap 목록
oc get configmaps
oc get cm

# ConfigMap 상세 정보
oc describe configmap <name>
oc describe cm/<name>

# ConfigMap 생성 (literal)
oc create configmap <name> --from-literal=key1=value1 --from-literal=key2=value2

# ConfigMap 생성 (파일)
oc create configmap <name> --from-file=path/to/file
oc create configmap <name> --from-file=key=path/to/file

# ConfigMap 생성 (디렉토리)
oc create configmap <name> --from-file=path/to/directory/

# YAML로 생성
oc create configmap <name> --from-literal=key=value --dry-run=client -o yaml > configmap.yaml

# ConfigMap 편집
oc edit configmap <name>

# ConfigMap 삭제
oc delete configmap <name>

# Deployment에 ConfigMap 연결
oc set env deployment/<name> --from=configmap/<configmap-name>
oc set volume deployment/<name> --add \
  --type=configmap \
  --configmap-name=<name> \
  --mount-path=/etc/config
```

### Secret 관리

```bash
# Secret 목록
oc get secrets

# Secret 상세 정보
oc describe secret <name>

# Generic Secret 생성
oc create secret generic <name> --from-literal=key1=value1
oc create secret generic <name> --from-file=path/to/file

# Docker registry Secret 생성
oc create secret docker-registry <name> \
  --docker-server=<registry-url> \
  --docker-username=<username> \
  --docker-password=<password> \
  --docker-email=<email>

# TLS Secret 생성
oc create secret tls <name> \
  --cert=path/to/cert.pem \
  --key=path/to/key.pem

# Secret 편집 (base64 인코딩 필요)
oc edit secret <name>

# Secret 값 확인 (base64 디코딩)
oc get secret <name> -o jsonpath='{.data.key}' | base64 --decode

# Secret 삭제
oc delete secret <name>

# Deployment에 Secret 연결
oc set env deployment/<name> --from=secret/<secret-name>
oc set volume deployment/<name> --add \
  --type=secret \
  --secret-name=<name> \
  --mount-path=/etc/secrets

# ServiceAccount에 Secret 연결 (imagePullSecrets)
oc secrets link default <secret-name> --for=pull
oc secrets link <serviceaccount> <secret-name> --for=mount
```

---

## 스케일링

### 수동 스케일링

```bash
# Deployment 스케일링
oc scale deployment/<name> --replicas=3
oc scale deploy/<name> --replicas=5

# ReplicaSet 스케일링
oc scale replicaset/<name> --replicas=3

# StatefulSet 스케일링
oc scale statefulset/<name> --replicas=3

# 현재 레플리카 수 확인
oc get deployment <name>
oc get deployment <name> -o jsonpath='{.spec.replicas}'

# 조건부 스케일링
oc scale deployment/<name> --current-replicas=2 --replicas=3
```

### 자동 스케일링 (HPA)

```bash
# HorizontalPodAutoscaler 생성
oc autoscale deployment/<name> --min=2 --max=10 --cpu-percent=80

# HPA with memory
oc autoscale deployment/<name> --min=2 --max=10 --cpu-percent=80 --memory-percent=80

# HPA 목록
oc get hpa

# HPA 상세 정보
oc describe hpa <name>

# HPA 실시간 모니터링
oc get hpa --watch

# HPA 편집
oc edit hpa <name>

# HPA 삭제
oc delete hpa <name>
```

---

## 로그 및 모니터링

### 로그 조회

```bash
# Pod 로그
oc logs <pod-name>
oc logs pod/<pod-name>

# 실시간 로그 (follow)
oc logs -f <pod-name>
oc logs --follow <pod-name>

# 특정 컨테이너 로그
oc logs <pod-name> -c <container-name>

# 이전 컨테이너 로그 (crashed 후)
oc logs <pod-name> --previous
oc logs <pod-name> -p

# 여러 Pod 로그 (라벨 selector)
oc logs -l app=nginx
oc logs -l app=nginx --all-containers=true

# 타임스탬프 표시
oc logs <pod-name> --timestamps

# 특정 시간 이후 로그
oc logs <pod-name> --since=1h
oc logs <pod-name> --since=2023-01-01T00:00:00Z

# 최근 N줄 로그
oc logs <pod-name> --tail=100
oc logs <pod-name> --tail=50 -f

# 로그 파일로 저장
oc logs <pod-name> > app.log

# Deployment 로그
oc logs deployment/<name>
oc logs deploy/<name> -f

# BuildConfig 로그
oc logs bc/<name>
oc logs -f bc/<name>

# Build 로그
oc logs build/<build-name>
oc logs -f build/<build-name>
```

### 리소스 모니터링

```bash
# Node 리소스 사용량
oc adm top nodes
oc adm top node <node-name>

# Pod 리소스 사용량
oc adm top pods
oc adm top pod <pod-name>

# 특정 네임스페이스의 Pod 사용량
oc adm top pods -n <namespace>

# 라벨로 필터링
oc adm top pods -l app=nginx

# 정렬
oc adm top pods --sort-by=cpu
oc adm top pods --sort-by=memory

# 컨테이너별 리소스 사용량
oc adm top pods --containers
```

### 이벤트 조회

```bash
# 모든 이벤트
oc get events
oc get events --all-namespaces

# 특정 네임스페이스 이벤트
oc get events -n <namespace>

# 시간순 정렬
oc get events --sort-by='.lastTimestamp'
oc get events --sort-by='.metadata.creationTimestamp'

# 특정 리소스 이벤트
oc get events --field-selector involvedObject.name=<pod-name>
oc get events --field-selector involvedObject.kind=Pod

# Warning 이벤트만
oc get events --field-selector type=Warning

# 실시간 모니터링
oc get events --watch

# 이벤트 상세 정보
oc describe events
```

---

## 디버깅

### 디버그 모드

```bash
# Pod 디버깅 (임시 디버그 컨테이너 생성)
oc debug <pod-name>

# Node 디버깅
oc debug node/<node-name>

# Deployment 디버깅
oc debug deployment/<name>

# 다른 이미지 사용
oc debug <pod-name> --image=busybox

# 컨테이너 오버라이드
oc debug <pod-name> --container=<container-name>

# 루트로 실행
oc debug <pod-name> --as-root
```

### 포트 포워딩

```bash
# 로컬 포트로 포워딩
oc port-forward <pod-name> 8080:8080
oc port-forward pod/<pod-name> 8080:8080

# 서로 다른 포트
oc port-forward <pod-name> 8080:80

# 여러 포트
oc port-forward <pod-name> 8080:80 8443:443

# Service 포트 포워딩
oc port-forward service/<name> 8080:80

# Deployment 포트 포워딩
oc port-forward deployment/<name> 8080:80

# 백그라운드 실행
oc port-forward <pod-name> 8080:8080 &
```

### 임시 테스트 Pod

```bash
# BusyBox Pod 실행
oc run -it --rm debug --image=busybox --restart=Never -- sh

# Alpine Pod 실행
oc run -it --rm debug --image=alpine --restart=Never -- sh

# Ubuntu Pod 실행
oc run -it --rm debug --image=ubuntu --restart=Never -- bash

# Curl 테스트
oc run -it --rm curl --image=curlimages/curl --restart=Never -- curl http://service-name:8080

# DNS 테스트
oc run -it --rm debug --image=busybox --restart=Never -- nslookup service-name

# 네트워크 테스트
oc run -it --rm debug --image=nicolaka/netshoot --restart=Never -- bash
```

---

## 리소스 관리

### 리소스 조회

```bash
# 모든 리소스
oc get all
oc get all --all-namespaces

# 특정 리소스 타입
oc get <resource-type>
oc get pods,services,deployments

# 라벨로 필터링
oc get all -l app=nginx
oc get all -l 'environment in (prod, staging)'

# 네임스페이스별
oc get all -n <namespace>

# 모든 네임스페이스
oc get pods --all-namespaces
oc get pods -A

# 출력 형식
oc get all -o wide
oc get all -o yaml
oc get all -o json
oc get all -o name

# 커스텀 컬럼
oc get pods -o custom-columns=NAME:.metadata.name,STATUS:.status.phase
```

### 리소스 편집

```bash
# 에디터로 리소스 편집
oc edit <resource-type> <name>
oc edit pod/<pod-name>
oc edit deployment/<name>

# YAML 패치
oc patch deployment <name> -p '{"spec":{"replicas":3}}'

# JSON 패치
oc patch deployment <name> --type=json -p '[{"op":"replace","path":"/spec/replicas","value":3}]'

# 전략적 병합 패치
oc patch deployment <name> --type=strategic -p '{"spec":{"replicas":3}}'
```

### 리소스 삭제

```bash
# 단일 리소스 삭제
oc delete <resource-type> <name>
oc delete pod/<pod-name>

# 여러 리소스 삭제
oc delete pod <pod1> <pod2> <pod3>

# 라벨로 삭제
oc delete pods -l app=nginx
oc delete all -l app=nginx

# 모든 리소스 삭제
oc delete all --all

# 파일로 삭제
oc delete -f <file.yaml>

# 강제 삭제
oc delete pod <pod-name> --force --grace-period=0

# Finalizer 무시하고 삭제
oc patch pod <pod-name> -p '{"metadata":{"finalizers":null}}'
```

### 리소스 라벨 및 애너테이션

```bash
# 라벨 추가/수정
oc label pod <pod-name> key=value
oc label deployment <name> env=production

# 라벨 제거
oc label pod <pod-name> key-

# 라벨 덮어쓰기
oc label pod <pod-name> key=value --overwrite

# 애너테이션 추가
oc annotate pod <pod-name> description="Production pod"

# 애너테이션 제거
oc annotate pod <pod-name> description-

# 라벨 확인
oc get pods --show-labels
```

---

## 보안 및 권한

### ServiceAccount 관리

```bash
# ServiceAccount 목록
oc get serviceaccounts
oc get sa

# ServiceAccount 상세 정보
oc describe serviceaccount <name>
oc describe sa/<name>

# ServiceAccount 생성
oc create serviceaccount <name>

# ServiceAccount 삭제
oc delete serviceaccount <name>

# Deployment에 ServiceAccount 연결
oc set serviceaccount deployment/<name> <sa-name>

# ServiceAccount 토큰 확인
oc sa get-token <sa-name>
```

### Role 및 RoleBinding

```bash
# Role 목록
oc get roles

# RoleBinding 목록
oc get rolebindings

# ClusterRole 목록
oc get clusterroles

# ClusterRoleBinding 목록
oc get clusterrolebindings

# Role 생성
oc create role <name> --verb=get,list --resource=pods

# RoleBinding 생성
oc create rolebinding <name> --role=<role-name> --user=<username>
oc create rolebinding <name> --role=<role-name> --serviceaccount=<namespace>:<sa-name>

# ClusterRole을 특정 namespace에 바인딩
oc adm policy add-role-to-user <role-name> <username>
oc adm policy add-role-to-user admin <username> -n <namespace>

# ClusterRole 바인딩
oc adm policy add-cluster-role-to-user <role-name> <username>

# 권한 확인
oc auth can-i <verb> <resource>
oc auth can-i create pods
oc auth can-i delete deployments --as <username>

# 사용자 권한 확인
oc policy who-can <verb> <resource>
oc policy who-can delete pods
```

### Security Context Constraints (SCC)

```bash
# SCC 목록
oc get scc

# SCC 상세 정보
oc describe scc <name>
oc describe scc restricted

# SCC 추가
oc adm policy add-scc-to-user <scc-name> <username>
oc adm policy add-scc-to-user anyuid system:serviceaccount:<namespace>:<sa-name>

# SCC 제거
oc adm policy remove-scc-from-user <scc-name> <username>

# Pod가 사용하는 SCC 확인
oc get pod <pod-name> -o yaml | grep "openshift.io/scc"

# ServiceAccount가 사용할 수 있는 SCC 확인
oc describe sa <sa-name>
```

---

## 네트워크

### NetworkPolicy

```bash
# NetworkPolicy 목록
oc get networkpolicies
oc get netpol

# NetworkPolicy 상세 정보
oc describe networkpolicy <name>

# NetworkPolicy 생성
oc create -f networkpolicy.yaml

# NetworkPolicy 삭제
oc delete networkpolicy <name>
```

### Ingress 관리

```bash
# Ingress 목록
oc get ingress

# Ingress 상세 정보
oc describe ingress <name>

# Ingress 생성
oc create ingress <name> --rule="host/path=service:port"

# Ingress 삭제
oc delete ingress <name>
```

---

## 스토리지

### PersistentVolume 및 PersistentVolumeClaim

```bash
# PV 목록
oc get persistentvolumes
oc get pv

# PVC 목록
oc get persistentvolumeclaims
oc get pvc

# PV 상세 정보
oc describe pv <name>

# PVC 상세 정보
oc describe pvc <name>

# PVC 생성
oc create -f pvc.yaml

# PVC 삭제
oc delete pvc <name>

# Deployment에 PVC 연결
oc set volume deployment/<name> --add \
  --type=persistentVolumeClaim \
  --claim-name=<pvc-name> \
  --mount-path=/data
```

### StorageClass

```bash
# StorageClass 목록
oc get storageclasses
oc get sc

# StorageClass 상세 정보
oc describe storageclass <name>

# 기본 StorageClass 확인
oc get sc -o jsonpath='{.items[?(@.metadata.annotations.storageclass\.kubernetes\.io/is-default-class=="true")].metadata.name}'
```

---

## 고급 명령어

### Quota 및 LimitRange

```bash
# ResourceQuota 목록
oc get resourcequotas
oc get quota

# ResourceQuota 상세 정보
oc describe quota <name>

# LimitRange 목록
oc get limitranges
oc get limits

# LimitRange 상세 정보
oc describe limitrange <name>

# 프로젝트 리소스 사용량
oc describe project <project-name>
```

### Template 관리

```bash
# Template 목록
oc get templates

# Template 처리
oc process -f template.yaml
oc process -f template.yaml -p PARAM1=value1

# Template 적용
oc process -f template.yaml | oc apply -f -

# Template 파라미터 확인
oc process --parameters -f template.yaml
```

### Job 및 CronJob

```bash
# Job 목록
oc get jobs

# Job 생성
oc create job <name> --image=<image> -- <command>

# Job 상세 정보
oc describe job <name>

# Job 삭제
oc delete job <name>

# CronJob 목록
oc get cronjobs

# CronJob 생성
oc create cronjob <name> --image=<image> --schedule="*/5 * * * *" -- <command>

# CronJob 일시 중지
oc patch cronjob <name> -p '{"spec":{"suspend":true}}'

# CronJob 재개
oc patch cronjob <name> -p '{"spec":{"suspend":false}}'
```

### 클러스터 관리 (관리자 권한 필요)

```bash
# Node 목록
oc get nodes
oc get nodes -o wide

# Node 상세 정보
oc describe node <node-name>

# Node 라벨
oc label node <node-name> key=value

# Node Drain (maintenance)
oc adm drain <node-name> --ignore-daemonsets --delete-emptydir-data

# Node Cordon (스케줄링 중지)
oc adm cordon <node-name>

# Node Uncordon (스케줄링 재개)
oc adm uncordon <node-name>

# Cluster Operators
oc get clusteroperators
oc get co

# ClusterVersion
oc get clusterversion

# 업그레이드 확인
oc adm upgrade
```

### 기타 유용한 명령어

```bash
# 현재 컨텍스트 정보
oc config view
oc config get-contexts

# API 호출
oc get --raw /api/v1/namespaces/<namespace>/pods

# 리소스 JSON Schema
oc explain <resource> --recursive

# Wait (조건 대기)
oc wait --for=condition=Ready pod/<pod-name>
oc wait --for=condition=Available deployment/<name> --timeout=60s

# Diff (변경사항 확인)
oc diff -f deployment.yaml

# 프록시 서버 시작
oc proxy --port=8080

# Completion (자동 완성)
source <(oc completion bash)
source <(oc completion zsh)
```

---

## 단축키 및 별칭

```bash
# 자주 사용하는 별칭 설정 (.bashrc or .zshrc)
alias k='oc'
alias kg='oc get'
alias kd='oc describe'
alias kdel='oc delete'
alias kl='oc logs'
alias kex='oc exec -it'
alias kgp='oc get pods'
alias kgd='oc get deployments'
alias kgs='oc get services'
alias kgn='oc get nodes'

# Tab completion 설정
source <(oc completion bash)
```

---

## 참고 리소스

- [OpenShift Documentation](https://docs.openshift.com/)
- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [OpenShift CLI Reference](https://docs.openshift.com/container-platform/latest/cli_reference/openshift_cli/getting-started-cli.html)

---

## 팁

1. **alias 사용**: 자주 사용하는 명령어는 별칭으로 설정
2. **Tab completion**: 자동 완성 기능 활성화로 생산성 향상
3. **-o wide**: 더 많은 정보를 표시할 때 유용
4. **--watch (-w)**: 실시간 모니터링 시 사용
5. **--dry-run**: 실제 적용 전 검증
6. **JSONPath**: 특정 필드만 추출할 때 효율적
7. **Labels**: 리소스 그룹 관리 및 필터링에 활용
