# =========================== MENU ====================================

# O kit abre direto neste menu: o comando do Mac (curl) so roda em Mac.
fogos_ano_novo
while true; do
  cabecalho
  echo "${CIANO}   MAC${FIM}"; echo
  echo "   [1] Instalar programas"
  echo "   [2] Correcao de erros"
  echo "   [3] Adicionar favoritos nos navegadores"
  echo "   [0] Sair"; echo
  case "$(ler_opcao 1 2 3 0)" in
    1) instalar_com_log; pausar ;;
    2) menu_correcoes ;;
    3) menu_favoritos ;;
    0) echo; echo "${AMARELO}   Ate logo!${FIM}"; exit 0 ;;
  esac
done
