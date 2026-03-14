#!/bin/bash
set -e

echo "--------------------------------------------------"
echo "SUÍTE DE TESTES DO MÓDULO BRID PAM (DOCKER)"
echo "--------------------------------------------------"

echo "[1/3] Verificando componentes..."
ls -l /lib/x86_64-linux-gnu/security/pam_brid.so
ls -l /usr/local/bin/brid-helper

echo "[2/3] Executando teste de autenticação PAM com pamtester (MODO MOCK)..."
export BRID_MOCK_SUCCESS=1

# pamtester <serviço> <usuário> <operação>
# Esperamos sucesso devido à variável de ambiente BRID_MOCK_SUCCESS
pamtester brid-test testuser authenticate

if [ $? -eq 0 ]; then
    echo "SUCESSO: Autenticação PAM passou!"
else
    echo "FALHA: Autenticação PAM falhou!"
    exit 1
fi

echo "[3/3] Executando helper diretamente no modo mock..."
brid-helper --mock-success

echo "--------------------------------------------------"
echo "TODOS OS TESTES PASSARAM COM SUCESSO!"
echo "--------------------------------------------------"
