FROM nginx:1.31.6-alpine

USER root
RUN apk upgrade --no-cache
USER 101:101

COPY . /usr/share/nginx/html

EXPOSE 8080