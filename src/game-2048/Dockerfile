FROM registry.suse.com/suse/nginx:1.27
WORKDIR /usr/share/nginx/html
COPY . .
COPY .docker/nginx.conf /etc/nginx/nginx.conf
EXPOSE 8080
# names the nginx user of the image by its uid, so that a Kubernetes pod with runAsNonRoot can check it
USER 499
# passes the configuration, because the image entrypoint replaces it with its own default when the user is not root
CMD ["nginx", "-c", "/etc/nginx/nginx.conf", "-g", "daemon off;"]
