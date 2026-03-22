#!/bin/bash
# =============================================================================
# run_load_test.sh - Executa o Teste de Carga no BlazeDemo
# =============================================================================
# Uso: ./scripts/run_load_test.sh [caminho_jmeter]
# Exemplo: ./scripts/run_load_test.sh /opt/apache-jmeter-5.6.3/bin/jmeter
# =============================================================================

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
JMETER_BIN="${1:-jmeter}"
JMX_FILE="$PROJECT_DIR/jmeter/load_test.jmx"
REPORTS_DIR="$PROJECT_DIR/reports"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
REPORT_DIR="$REPORTS_DIR/load_test_$TIMESTAMP"
JTL_FILE="$REPORTS_DIR/load_test_results.jtl"

echo "======================================================"
echo " BlazeDemo - Teste de Carga"
echo " Alvo: 250 req/s | P90 < 2000ms"
echo " JMX : $JMX_FILE"
echo " Data: $(date)"
echo "======================================================"

# Valida JMeter
if ! command -v "$JMETER_BIN" &> /dev/null; then
  echo "[ERRO] JMeter não encontrado em: $JMETER_BIN"
  echo "       Passe o caminho como argumento ou adicione ao PATH."
  echo "       Exemplo: ./scripts/run_load_test.sh /opt/apache-jmeter-5.6.3/bin/jmeter"
  exit 1
fi

echo "[INFO] JMeter encontrado: $($JMETER_BIN --version 2>&1 | head -1)"

# Cria diretórios
mkdir -p "$REPORTS_DIR"
mkdir -p "$REPORT_DIR"

# Remove resultados anteriores se existirem
[ -f "$JTL_FILE" ] && rm -f "$JTL_FILE"

echo "[INFO] Iniciando execução do teste de carga..."
echo "[INFO] Duração estimada: ~6 minutos (60s ramp-up + 300s execução)"
echo ""

# Executa JMeter no modo CLI (não-GUI)
"$JMETER_BIN" \
  -n \
  -t "$JMX_FILE" \
  -l "$JTL_FILE" \
  -e \
  -o "$REPORT_DIR" \
  -Jjmeter.reportgenerator.overall_granularity=5000 \
  -j "$REPORTS_DIR/load_test_$TIMESTAMP.log" \
  2>&1 | tee "$REPORTS_DIR/load_test_console_$TIMESTAMP.log"

EXIT_CODE=$?

echo ""
echo "======================================================"
if [ $EXIT_CODE -eq 0 ]; then
  echo " [OK] Teste concluído com sucesso!"
  echo " Relatório HTML: $REPORT_DIR/index.html"
  echo " Resultados JTL: $JTL_FILE"
else
  echo " [ATENÇÃO] Teste finalizado com código: $EXIT_CODE"
  echo " Verifique os logs em: $REPORTS_DIR/"
fi
echo "======================================================"

# Abre relatório se possível
if [ -f "$REPORT_DIR/index.html" ] && command -v xdg-open &> /dev/null; then
  echo "[INFO] Abrindo relatório no navegador..."
  xdg-open "$REPORT_DIR/index.html" &
fi

exit $EXIT_CODE
