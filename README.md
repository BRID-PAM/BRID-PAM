# BRID - Validação de Idade Gov.br via PAM

O BRID é um Módulo de Autenticação Pluggable (PAM) para Linux que se integra ao [Gov.br](https://www.gov.br) para fornecer verificação de idade segura, confiável e com preservação de privacidade para logins no sistema.

## Funcionalidades
- **Integração OIDC**: Utiliza o fluxo OpenID Connect do Gov.br.
- **Conformidade**: Projetado para atender aos requisitos da **PL 2.628/2022 (ECA Digital)**.
- **Verificação de Confiabilidade**: Impõe níveis de conta Gov.br (Prata/Ouro) para identidades verificadas.
- **Privacidade em Primeiro Lugar**: Nenhum dado pessoal (como CPF) é armazenado localmente.
- **Instalação Fácil**: Instalação simples baseada em Makefile para Arch Linux e outros.

## Componentes
- `libpam_brid.so`: O módulo PAM principal.
- `brid-helper`: Um utilitário de CLI que gerencia o fluxo OIDC e o callback do navegador.

## Início Rápido

### 1. Requisitos
- Rust (Cargo)
- Um navegador (para autenticação no Gov.br)
- Credenciais da API do Gov.br (Client ID/Secret)

### 2. Compilar e Instalar
```bash
make build
make install
```

### 3. Configurar
Copie a configuração de exemplo e adicione suas credenciais:
```bash
sudo cp config.toml.example /etc/brid/config.toml
# Edite /etc/brid/config.toml com seu Client ID e Secret
```

### 4. Habilitar no PAM
Adicione o módulo à sua configuração do PAM (ex: `/etc/pam.d/system-auth`):
```text
auth required pam_brid.so
```

## Testes com Mock
Para testar sem credenciais reais do Gov.br:
```bash
make test-mock
```

## Licença
Licenciado sob a [LICENÇA BRID-PAM](./LICENSE).
