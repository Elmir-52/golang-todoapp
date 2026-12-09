include .env
export

export PROJECT_ROOT=$(shell pwd)

.PHONY: env-up
env-up:
	@docker compose up -d todoapp-postgres

.PHONY: env-down
env-down:
	@docker compose down todoapp-postgres port-forwarder

.PHONY: env-cleanup
env-cleanup:
	@read -p "Очитстить все volume файлы окружения? Опасность утери данных. [Y/n]: " ans; \
	if [ "$$ans" = "Y" ]; then \
		docker compose down todoapp-postgres && \
		rm -rf out/pgdata && \
		echo "Файлы окружения очищены"; \
	else \
		echo "Очистка окружения отменена"; \
	fi

.PHONY: env-port-forward
env-port-forward:
	@docker compose up -d port-forwarder

.PHONY: env-port-close
env-port-close:
	@docker compose down port-forwarder

.PHONY: migrate-create
migrate-create:
	@if [ -z "$(seq)" ]; then \
		echo "Отсутствует необходимый параметр seq. Пример make migrate create seq=init"; \
		exit 1; \
	fi; \
	docker compose run --rm todoapp-postgres-migrate \
		create \
		-ext sql \
		-dir migrations \
		-seq "$(seq)"

.PHONY: migrate-up
migrate-up:
	@make migrate-action action=up

.PHONY: migrate-down
migrate-down:
	@make migrate-action action=down

.PHONY: migrate-action
migrate-action:
	@if [ -z "$(action)" ]; then \
		echo "Отсутствует необходимый параметр action. Пример make migrate-action action=up"; \
		exit 1; \
	fi; \
	docker compose run --rm todoapp-postgres-migrate \
		-path /migrations \
		-database postgres://${POSTGRES_USER}:${POSTGRES_PASSWORD}@todoapp-postgres:5432/${POSTGRES_DB}?sslmode=disable \
		"$(action)"
