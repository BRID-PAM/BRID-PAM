build:
	cargo build

install: build
	sudo cp target/debug/liblibpam_brid.so /usr/lib/security/pam_brid.so
	sudo cp target/debug/brid-helper /usr/local/bin/brid-helper

test-pam:
	# Nota: Isso requer o pamtester instalado
	pamtester login <seu-usuario> authenticate

test-mock: build
	./target/debug/brid-helper --mock-success

clean:

	cargo clean
