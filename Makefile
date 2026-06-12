.PHONY: test integration lint install

test:
	./tests/test-cli.sh

integration:
	./tests/test-integration.sh

lint:
	shellcheck bin/mssql-local install.sh tests/*.sh

install:
	./install.sh
