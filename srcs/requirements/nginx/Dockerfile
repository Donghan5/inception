FROM debian:bookworm

ARG DOMAIN_NAME

RUN apt-get update \
	&& apt-get install -y --no-install-recommends nginx openssl \
	&& rm -rf /var/lib/apt/lists/*

RUN openssl req -x509 -newkey rsa:4096 -nodes -days 365 \
	-subj "/C=FR/L=Paris/O=42/CN=${DOMAIN_NAME}" \
	-addext "subjectAltName=DNS:${DOMAIN_NAME}" \
	-keyout /etc/ssl/private/inception.key \
	-out /etc/ssl/certs/inception.crt

COPY conf/nginx.conf /etc/nginx/nginx.conf
RUN sed -i "s/DOMAIN_NAME/${DOMAIN_NAME}/" /etc/nginx/nginx.conf

EXPOSE 443

CMD ["nginx", "-g", "daemon off;"]
