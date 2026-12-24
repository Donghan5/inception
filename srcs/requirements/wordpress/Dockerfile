FROM debian:bookworm

ARG WORDPRESS_VERSION=7.2
ARG WP_CLI_VERSION=2.12.0

RUN apt-get update \
	&& apt-get install -y --no-install-recommends ca-certificates curl \
		php8.2-fpm php8.2-cli php8.2-curl php8.2-gd php8.2-mbstring php8.2-mysql php8.2-xml php8.2-zip \
	&& rm -rf /var/lib/apt/lists/*

RUN curl -fsSL -o /usr/local/bin/wp \
		https://github.com/wp-cli/wp-cli/releases/download/v${WP_CLI_VERSION}/wp-cli-${WP_CLI_VERSION}.phar \
	&& chmod +x /usr/local/bin/wp

# The site itself lives in a volume, start.sh copies the files there
RUN mkdir -p /usr/src/wordpress /run/php \
	&& curl -fsSL https://wordpress.org/wordpress-${WORDPRESS_VERSION}.tar.gz \
		| tar -xz -C /usr/src/wordpress --strip-components=1

COPY conf/www.conf /etc/php/8.2/fpm/pool.d/www.conf
COPY conf/login-redirect.php /usr/src/wordpress/wp-content/mu-plugins/login-redirect.php
COPY tools/start.sh /start.sh

WORKDIR /var/www/html

EXPOSE 9000

CMD ["sh", "/start.sh"]
