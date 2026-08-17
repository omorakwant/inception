all:
	@mkdir -p /home/odahriz/data/mariadb /home/odahriz/data/wordpress
	docker-compose -f srcs/docker-compose.yml up -d --build

down:
	docker-compose -f srcs/docker-compose.yml down

clean: down
	docker-compose -f srcs/docker-compose.yml down -v --rmi all

fclean: clean
	sudo rm -rf /home/odahriz/data/mariadb/*
	sudo rm -rf /home/odahriz/data/wordpress/*

re: fclean all

.PHONY: all down clean fclean re
