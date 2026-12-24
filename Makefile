COMPOSE		= docker compose -f srcs/docker-compose.yml
ENV_FILE	= srcs/.env
DATA_PATH	= $(shell sed -n 's/^DATA_PATH=//p' $(ENV_FILE) 2>/dev/null)

all: check
	mkdir -p "$(DATA_PATH)/mariadb" "$(DATA_PATH)/wordpress"
	$(COMPOSE) up -d --build

check:
	@test -f $(ENV_FILE) || { echo "Copy srcs/.env.example to $(ENV_FILE) and fill it in"; exit 1; }
	@test -n "$(DATA_PATH)" || { echo "DATA_PATH is missing in $(ENV_FILE)"; exit 1; }

stop:
	$(COMPOSE) stop

# Removes the containers, the site and the database stay in DATA_PATH
clean: check
	$(COMPOSE) down -v

# Also removes the images of this project and all data. The files belong to the
# users inside the containers, so sudo is needed
fclean: check
	$(COMPOSE) down -v --rmi local
	sudo rm -rf "$(DATA_PATH)/mariadb" "$(DATA_PATH)/wordpress"

re: clean
	$(MAKE) all

.PHONY: all check stop clean fclean re
