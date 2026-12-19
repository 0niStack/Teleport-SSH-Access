.PHONY: help env install-proxy create-user token status install-node login ssh

help:
	@echo "VM1:      make install-proxy | create-user | token | status"
	@echo "VM2:      make install-node"
	@echo "Laptop:   make login | make ssh HOST=<node> [LOGIN=ubuntu]"

env:
	@test -f .env || (cp .env.example .env && echo "Created .env, edit it first")

install-proxy: env
	bash 01-proxy/install.sh

create-user: env
	bash 01-proxy/create-user.sh

token:
	bash 01-proxy/token.sh

status:
	sudo tctl status

install-node: env
	bash 02-node/join.sh

login: env
	bash 03-client/login.sh

LOGIN ?= ubuntu
ssh:
	tsh ssh $(LOGIN)@$(HOST)
