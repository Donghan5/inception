#!/bin/sh
set -e

mkdir -p /run/mysqld
chown mysql:mysql /run/mysqld /var/lib/mysql

# First start: the directory of the site's database does not exist yet
if [ ! -d "/var/lib/mysql/$SQL_DATABASE" ]; then
	mariadb-install-db --user=mysql --datadir=/var/lib/mysql > /dev/null

	# --bootstrap runs the statements without opening the server to anyone
	mariadbd --user=mysql --bootstrap <<-EOF
		FLUSH PRIVILEGES;
		ALTER USER 'root'@'localhost' IDENTIFIED BY '$SQL_ROOT_PASSWORD';
		CREATE USER IF NOT EXISTS '$SQL_USER'@'%' IDENTIFIED BY '$SQL_PASSWORD';
		GRANT ALL PRIVILEGES ON \`$SQL_DATABASE\`.* TO '$SQL_USER'@'%';
		CREATE DATABASE \`$SQL_DATABASE\`;
	EOF
fi

# exec makes the server process 1, so that it receives the stop signal
exec mariadbd --user=mysql
