#!/bin/sh
set -e

# Runs WP-CLI as the user that owns the site
as_www() {
	setpriv --reuid=www-data --regid=www-data --clear-groups "$@" --url="https://$DOMAIN_NAME"
}

if [ ! -e wp-config.php ]; then
	cp -r /usr/src/wordpress/. .
	chown -R www-data:www-data .
	as_www wp config create --dbhost=mariadb --dbname="$SQL_DATABASE" \
		--dbuser="$SQL_USER" --dbpass="$SQL_PASSWORD"
fi

if ! as_www wp core is-installed; then
	as_www wp core install --title="$SITE_TITLE" --skip-email \
		--admin_user="$ADMIN_USER" --admin_password="$ADMIN_PASSWORD" --admin_email="$ADMIN_EMAIL"
	as_www wp user create "$USER1_LOGIN" "$USER1_MAIL" --role=author --user_pass="$USER1_PASS"
fi

# exec makes PHP-FPM process 1, so that it receives the stop signal
exec php-fpm8.2 --nodaemonize
