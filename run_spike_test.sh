#!/bin/bash
# =============================================================================
# run_spike_test.sh - Executa o Teste de Pico no BlazeDemo
# =============================================================================
# Uso: ./scripts/run_spike_test.sh [caminho_jmeter]
# =============================================================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
JMETER_BIN="${1:-jmeter}"
JMX_FILE="$PROJECT_DIR/jmeter/spike_test.jmx"
REPORTS_DIR="$PROJECT_DIR/reports"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
REPORT_DIR="$REPORTS_DIR/spike_test_$TIMESTAMP"
JTL_FILE="$REPORTS_DIR/spike_test_results.jtl"

echo "======================================================"
echo " BlazeDemo - Teste de Pico (Spike Test)"
echo " Carga Base: 100 threads | Pico: +200 threads em 5s"
echo " Duração do Pico: 60 segundos"
echo " Data: $(date)"
echo "======================================================"

if ! command -v "$JMETER_BIN" &> /dev/null; then
  echo "[ERRO] JMeter não encontrado em: $JMETER_BIN"
  exit 1
fi

echo "[INFO] JMeter: $($JMETER_BIN --version 2>&1 | head -1)"

mkdir -p "$REPORTS_DIR"
mkdir -p "$REPORT_DIR"
[ -f "$JTL_FILE" ] && rm -f "$JTL_FILE"

echo "[INFO] Iniciando Spike Test..."
echo "[INFO] Duração estimada: ~12 minutos"
echo "[INFO] Estrutura do teste:"
echo "         0s  - 30s : Ramp-up carga base (100 threads)"
echo "        30s - 120s : Carga base estável"
echo "       120s - 125s : PICO - Injeção de 200 threads adicionais"
echo "       125s - 180s : Pico sustentado (300 threads totais)"
echo "       180s - 300s : Recuperação (apenas 100 threads)"
echo "       300s - 600s : Validação pós-pico"
echo ""

"$JMETER_BIN" \
  -n \
  -t "$JMX_FILE" \
  -l "$JTL_FILE" \
  -e \
  -o "$REPORT_DIR" \
  -Jjmeter.reportgenerator.overall_granularity=5000 \
  -j "$REPORTS_DIR/spike_test_$TIMESTAMP.log" \
  2>&1 | tee "$REPORTS_DIR/spike_console_$TIMESTAMP.log"

EXIT_CODE=$?

echo ""
echo "======================================================"
if [ $EXIT_CODE -eq 0 ]; then
  echo " [OK] Spike Test concluído!"
  echo " Relatório HTML: $REPORT_DIR/index.html"
  echo " Resultados JTL: $JTL_FILE"
else
  echo " [ATENÇÃO] Teste finalizado com código: $EXIT_CODE"
fi
echo "======================================================"

if [ -f "$REPORT_DIR/index.html" ] && command -v xdg-open &> /dev/null; then
  xdg-open "$REPORT_DIR/index.html" &
fi

exit $EXIT_CODE
