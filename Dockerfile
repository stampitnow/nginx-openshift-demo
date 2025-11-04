# Multi-stage build for optimized image
FROM nginx:1.25-alpine

# 메타데이터
LABEL maintainer="your-email@example.com" \
      description="Sample Nginx application for OpenShift" \
      version="1.0"

# OpenShift는 임의의 사용자 ID로 컨테이너를 실행하므로
# 적절한 권한 설정이 필요합니다
RUN chmod -R g+rwx /var/cache/nginx /var/run /var/log/nginx && \
    chgrp -R 0 /var/cache/nginx /var/run /var/log/nginx && \
    chmod -R g+rwx /etc/nginx && \
    chgrp -R 0 /etc/nginx

# HTML 파일 복사
COPY html/ /usr/share/nginx/html/

# Nginx 설정 복사
COPY nginx.conf /etc/nginx/nginx.conf

# OpenShift는 기본적으로 1024 이하의 포트를 사용할 수 없으므로
# 8080 포트 사용
EXPOSE 8080

# nginx 사용자로 실행 (OpenShift에서 임의의 UID로 오버라이드됨)
USER nginx

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget --quiet --tries=1 --spider http://localhost:8080/ || exit 1

CMD ["nginx", "-g", "daemon off;"]
