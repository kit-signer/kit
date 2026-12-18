# ============================ TELA ===================================

# Touca de Natal em cima do "C" do logo: aparece sozinha de 1/dez a 6/jan
touca_natal() {
  local hoje="${1:-$(date +%m%d)}" branco=$'\033[97m'
  [ "$((10#$hoje))" -ge 1201 ] || [ "$((10#$hoje))" -le 106 ] || return 0
  echo "${VERMELHO}        ___${FIM}"
  echo "${VERMELHO}      .'   '.${FIM}"
  echo "${VERMELHO}     /_____\\ ${branco}(_)${FIM}"
  echo "${branco}    (_______)${FIM}"
}

# Fogos de Ano Novo: animacao de uns 4 segundos ao abrir o kit, de 29/dez a 6/jan.
# Cada fogo = coluna;linha;quadro em que sobe;cor. Cada ponto da explosao = dx;dy (em decimos).
fogos_ano_novo() {
  local hoje="${1:-$(date +%m%d)}" ano="${2:-$(date +%Y)}"
  [ "$((10#$hoje))" -ge 1229 ] || [ "$((10#$hoje))" -le 106 ] || return 0
  [ "$((10#$hoje))" -ge 1229 ] && ano=$((ano + 1))
  local linhas colunas
  read -r linhas colunas <<< "$({ stty size < /dev/tty; } 2>/dev/null)"
  [ "${linhas:-0}" -ge 20 ] && [ "${colunas:-0}" -ge 66 ] || return 0   # janela pequena: pula
  local fogos="14;7;0;91 48;6;3;93 31;8;7;96 55;8;11;95 11;6;14;92 33;6;18;93"
  local pontos="20;0 17;5 10;9 0;10 -10;9 -17;5 -20;0 -17;-5 -10;-9 0;-10 10;-9 17;-5"
  local marcas=("@" "*" "*" "+" "o" ".")
  local esc=$'\033' q f p cx cy ini cor dx dy t y r x antes="" quadro apagar
  trap 'printf "\033[0m\033[?25h"; exit 130' INT   # Ctrl+C: devolve o cursor
  clear
  printf '\033[?25l\033[18;26H\033[97mFELIZ ANO NOVO!  %s\033[0m' "$ano"
  for ((q = 0; q < 30; q++)); do
    quadro=""; apagar=""
    for f in $fogos; do
      IFS=';' read -r cx cy ini cor <<< "$f"
      t=$((q - ini)); [ "$t" -ge 0 ] || continue
      y=$((16 - t * 2))
      if [ "$y" -gt "$cy" ]; then   # subindo
        quadro="$quadro$esc[$y;${cx}H$esc[${cor}m|"; apagar="$apagar$esc[$y;${cx}H "
        continue
      fi
      r=$((t - (16 - cy + 1) / 2)); [ "$r" -le 5 ] || continue
      for p in $pontos; do          # estourando
        IFS=';' read -r dx dy <<< "$p"
        x=$((cx + dx * r / 10)); y=$((cy + dy * r / 10))
        quadro="$quadro$esc[$y;${x}H$esc[${cor}m${marcas[$r]}"; apagar="$apagar$esc[$y;${x}H "
        [ "$r" -ge 3 ] || continue
        x=$((cx + dx * (r - 2) / 10)); y=$((cy + dy * (r - 2) / 10))
        quadro="$quadro$esc[$y;${x}H$esc[97m."; apagar="$apagar$esc[$y;${x}H "
      done
    done
    printf '%s' "$antes$quadro"; antes="$apagar"
    sleep 0.1
  done
  printf '%s' "$antes"; sleep 0.6
  printf '\033[0m\033[?25h'
  trap - INT
}

cabecalho() {
  clear
  printf '\033]0;%s - Kit de TI\007' "$EMPRESA"
  echo
  touca_natal
  echo "${AMARELO}     ____    _        _        _      _     "
  echo "    / ___|  / \\      / \\      / \\    | |    "
  echo "   | |     / _ \\    / _ \\    / _ \\   | |    "
  echo "   | |___ / ___ \\  / ___ \\  / ___ \\  | |___ "
  echo "    \\____/_/   \\_\\/_/   \\_\\/_/   \\_\\ |_____|${FIM}"
  echo
  echo "   Kit de TI  |  Configuracao de maquina"
  echo "${CINZA}   Computador: $(scutil --get ComputerName 2>/dev/null || hostname)   Usuario: $(stat -f%Su /dev/console)${FIM}"
  status_token
  echo "${CINZA}   -------------------------------------------${FIM}"
  echo
}

# Nomes dos aparelhos USB conectados (o token informa o proprio nome, ex.: "StarSign CUT S")
nomes_usb() {
  ioreg -p IOUSB -l -w0 2>/dev/null | sed -n 's/.*"USB Product Name" = "\(.*\)"/\1/p'
}

# Linha do token no cabecalho
status_token() {
  local nome linha padrao tipo busca driver achou=0
  while IFS= read -r nome; do
    [ -n "$nome" ] || continue
    for linha in "${TIPOS_TOKEN[@]}"; do
      IFS=';' read -r padrao tipo busca driver <<< "$linha"
      echo "$nome" | grep -qiE "$padrao" || continue
      achou=1
      if [ -z "$busca" ]; then echo "${CINZA}   Token: $tipo conectado ${AMARELO}(driver nao vem no kit)${FIM}"
      elif instalado "$busca"; then echo "${CINZA}   Token: $tipo conectado ${VERDE}(driver $driver instalado)${FIM}"
      else echo "${CINZA}   Token: $tipo conectado ${VERMELHO}(FALTA o driver $driver: use Instalar programas)${FIM}"; fi
      break
    done
  done <<< "$(nomes_usb)"
  [ "$achou" = "1" ] || echo "${CINZA}   Token: nenhum conectado${FIM}"
}

ler_opcao() {
  local op v
  while true; do
    op="$(perguntar "Escolha uma opcao: ")"
    for v in "$@"; do [ "$op" = "$v" ] && { echo "$op"; return; }; done
    echo "${AMARELO}   Opcao invalida. Digite: $*${FIM}" >&2
  done
}

pausar() { echo; perguntar "Pressione Enter para voltar ao menu" > /dev/null; }


