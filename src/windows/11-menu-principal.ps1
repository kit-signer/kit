# =========================== MENU ====================================

# O kit abre direto neste menu: o comando do Windows (irm) so roda em Windows.
Mostrar-FogosAnoNovo
while ($true) {
    Mostrar-Cabecalho
    Write-Host "   WINDOWS" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "   [1] Instalar programas"
    Write-Host "   [2] Correcao de erros"
    Write-Host "   [3] Desinstalar programas"
    Write-Host "   [4] Adicionar favoritos nos navegadores"
    Write-Host "   [0] Sair"
    Write-Host ""
    switch (Ler-Opcao @("1", "2", "3", "4", "0")) {
        "1" { Instalar-Windows; $script:CacheToken = $null; Pausar }
        "2" { Menu-Correcoes }
        "3" { Menu-Desinstalar; $script:CacheToken = $null }
        "4" { Menu-Favoritos }
        "0" { Limpar-Historico; Write-Host ""; Write-Host "   Ate logo!" -ForegroundColor DarkYellow; return }
    }
}
