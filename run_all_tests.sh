#!/bin/bash
# =============================================================================
# run_all_tests.sh - Executa Load Test e Spike Test em sequência
# =============================================================================
# Uso: ./scripts/run_all_tests.sh [caminho_jmeter]
# =============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
JMETER_BIN="${1:-jmeter}"

echo "=============================================="
echo " BlazeDemo - Suíte Completa de Performance"
echo " Load Test + Spike Test"
echo "=============================================="
echo ""

echo "[1/2] Executando Teste de Carga..."
"$SCRIPT_DIR/run_load_test.sh" "$JMETER_BIN"
echo ""
echo "[INFO] Aguardando 30 segundos antes do Spike Test..."
sleep 30

echo "[2/2] Executando Teste de Pico..."
"$SCRIPT_DIR/run_spike_test.sh" "$JMETER_BIN"

echo ""
echo "=============================================="
echo " Todos os testes concluídos!"
echo " Relatórios em: $(dirname "$SCRIPT_DIR")/reports/"
echo "=============================================="
