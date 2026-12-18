# ============================ TELA ===================================

# Touca de Natal em cima do "C" do logo: aparece sozinha de 1/dez a 6/jan
function Mostrar-ToucaNatal([datetime]$hoje = (Get-Date)) {
    if (-not ($hoje.Month -eq 12 -or ($hoje.Month -eq 1 -and $hoje.Day -le 6))) { return }
    Write-Host "        ___" -ForegroundColor Red
    Write-Host "      .'   '." -ForegroundColor Red
    Write-Host "     /_____\ " -ForegroundColor Red -NoNewline
    Write-Host "(_)" -ForegroundColor White
    Write-Host "    (_______)" -ForegroundColor White
}

# Fogos de Ano Novo: animacao de uns 4 segundos ao abrir o kit, de 29/dez a 6/jan.
# Qualquer tecla pula. Se a janela nao deixar animar, o kit so segue para o menu.
# Cada fogo = coluna, linha, quadro em que sobe, cor. Pontos da explosao em decimos.
function Mostrar-FogosAnoNovo([datetime]$hoje = (Get-Date)) {
    $fimDoAno = $hoje.Month -eq 12 -and $hoje.Day -ge 29
    if (-not ($fimDoAno -or ($hoje.Month -eq 1 -and $hoje.Day -le 6))) { return }
    $ano = $(if ($fimDoAno) { $hoje.Year + 1 } else { $hoje.Year })
    $fogos = @(@(14, 7, 0, "Red"), @(48, 6, 3, "Yellow"), @(31, 8, 7, "Cyan"), @(55, 8, 11, "Magenta"), @(11, 6, 14, "Green"), @(33, 6, 18, "Yellow"))
    $pontos = @(@(20, 0), @(17, 5), @(10, 9), @(0, 10), @(-10, 9), @(-17, 5), @(-20, 0), @(-17, -5), @(-10, -9), @(0, -10), @(10, -9), @(17, -5))
    $marcas = "@", "*", "*", "+", "o", "."
    try {
        if ([Console]::WindowHeight -lt 20 -or [Console]::WindowWidth -lt 66) { return }
        Clear-Host
        [Console]::CursorVisible = $false
        [Console]::SetCursorPosition(25, 17)
        Write-Host "FELIZ ANO NOVO!  $ano" -ForegroundColor White -NoNewline
        $antes = @()
        for ($q = 0; $q -lt 30; $q++) {
            if ([Console]::KeyAvailable) { [void][Console]::ReadKey($true); break }
            $quadro = @()
            foreach ($f in $fogos) {
                $cx, $cy, $ini, $cor = $f
                $t = $q - $ini
                if ($t -lt 0) { continue }
                $y = 16 - $t * 2
                if ($y -gt $cy) { $quadro += , @($cx, $y, "|", $cor); continue }   # subindo
                $r = $t - [int][Math]::Truncate((16 - $cy + 1) / 2)
                if ($r -gt 5) { continue }
                foreach ($p in $pontos) {                                          # estourando
                    $quadro += , @(($cx + [int][Math]::Truncate($p[0] * $r / 10)), ($cy + [int][Math]::Truncate($p[1] * $r / 10)), $marcas[$r], $cor)
                    if ($r -ge 3) { $quadro += , @(($cx + [int][Math]::Truncate($p[0] * ($r - 2) / 10)), ($cy + [int][Math]::Truncate($p[1] * ($r - 2) / 10)), ".", "White") }
                }
            }
            foreach ($c in $antes) { [Console]::SetCursorPosition($c[0] - 1, $c[1] - 1); [Console]::Write(" ") }
            foreach ($c in $quadro) { [Console]::SetCursorPosition($c[0] - 1, $c[1] - 1); Write-Host $c[2] -ForegroundColor $c[3] -NoNewline }
            $antes = $quadro
            Start-Sleep -Milliseconds 90
        }
        foreach ($c in $antes) { [Console]::SetCursorPosition($c[0] - 1, $c[1] - 1); [Console]::Write(" ") }
        Start-Sleep -Milliseconds 500
    } catch { }
    finally { try { [Console]::CursorVisible = $true } catch { } }
}

function Mostrar-Cabecalho {
    Clear-Host
    $Host.UI.RawUI.WindowTitle = "$Empresa - Kit de TI"
    Write-Host ""
    Mostrar-ToucaNatal
    Write-Host "     ____    _        _        _      _     " -ForegroundColor DarkYellow
    Write-Host "    / ___|  / \      / \      / \    | |    " -ForegroundColor DarkYellow
    Write-Host "   | |     / _ \    / _ \    / _ \   | |    " -ForegroundColor DarkYellow
    Write-Host "   | |___ / ___ \  / ___ \  / ___ \  | |___ " -ForegroundColor DarkYellow
    Write-Host "    \____/_/   \_\/_/   \_\/_/   \_\ |_____|" -ForegroundColor DarkYellow
    Write-Host ""
    Write-Host "   Kit de TI  |  Configuracao de maquina" -ForegroundColor Gray
    Write-Host "   Computador: $env:COMPUTERNAME   Usuario: $env:USERNAME" -ForegroundColor DarkGray
    Mostrar-StatusToken
    Write-Host "   -------------------------------------------" -ForegroundColor DarkGray
    Write-Host ""
}

# Tokens conectados agora. O tipo vem do nome que o USB informa (o Windows costuma
# chamar todos de "Usbccid Smartcard Reader") ou do codigo do fabricante no USB.
# So conta aparelho FISICO no USB: o driver do SafeNet cria leitores virtuais
# ("Aladdin VR/IFD Handler", com Id ROOT\...) que existem mesmo sem token nenhum.
# Cada token aparece uma vez so, mesmo que o Windows o divida em varias partes.
function Ler-Tokens {
    $itens = @()
    $vistos = @{}
    $vids = @($TiposToken | Where-Object { $_.Vid } | ForEach-Object { $_.Vid })
    foreach ($d in @(Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue | Where-Object { $_.InstanceId -like 'USB\VID_*' })) {
        $vid = $(if ($d.InstanceId -match 'VID_([0-9A-F]{4})') { $Matches[1] } else { "" })
        $leitor = $d.Class -in "SmartCardReader", "SmartCard"
        $porNome = [bool]($TiposToken | Where-Object { "$($d.FriendlyName) $($d.Manufacturer)" -match $_.Padrao })
        if (-not ($leitor -or $porNome -or ($vids -contains $vid))) { continue }
        # mesmo aparelho = mesmo fabricante/modelo (VID/PID), sem o pedaco "&MI_xx" de cada parte
        $chave = (($d.InstanceId -split '\\')[1] -replace '&MI_[0-9A-F]{2}', '')
        if ($vistos.ContainsKey($chave)) { continue }
        $vistos[$chave] = $true
        $usb = (Get-PnpDeviceProperty -InstanceId $d.InstanceId -KeyName 'DEVPKEY_Device_BusReportedDeviceDesc' -ErrorAction SilentlyContinue).Data
        $itens += Classificar-Token $usb $d.FriendlyName $d.Manufacturer $vid
    }
    return $itens
}

function Classificar-Token($usb, $nomeWindows, $fabricante, $vid = "") {
    $texto = "$usb $nomeWindows $fabricante"
    $tipo = $TiposToken | Where-Object { $texto -match $_.Padrao } | Select-Object -First 1
    if (-not $tipo -and $vid) { $tipo = $TiposToken | Where-Object { $_.Vid -eq $vid } | Select-Object -First 1 }
    return [pscustomobject]@{
        Nome       = (@($usb, $nomeWindows) | Where-Object { $_ } | Select-Object -First 1)
        Tipo       = $(if ($tipo) { $tipo.Tipo } else { $null })
        Driver     = $(if ($tipo) { $tipo.Driver } else { $null })
        DriverNome = $(if ($tipo) { $tipo.DriverNome } else { $null })
    }
}

# Linha do token no cabecalho. Guarda a leitura por 10 s para as telas nao ficarem lentas.
function Mostrar-StatusToken {
    if (-not $script:CacheToken -or ((Get-Date) - $script:CacheToken.Hora).TotalSeconds -gt 10) {
        $script:CacheToken = @{ Hora = Get-Date; Tokens = @(Ler-Tokens) }
    }
    $tokens = $script:CacheToken.Tokens
    if ($tokens.Count -eq 0) {
        Write-Host "   Token: nenhum conectado" -ForegroundColor DarkGray
        return
    }
    foreach ($t in $tokens) {
        if (-not $t.Tipo) { Write-Host "   Leitor/token conectado: $($t.Nome)" -ForegroundColor Gray; continue }
        Write-Host "   Token: $($t.Tipo) conectado " -ForegroundColor Gray -NoNewline
        if (-not $t.Driver) { Write-Host "(driver nao vem no kit)" -ForegroundColor Yellow }
        elseif (Test-Instalado $t.Driver) { Write-Host "(driver $($t.DriverNome) instalado)" -ForegroundColor Green }
        else { Write-Host "(FALTA o driver $($t.DriverNome): use Instalar programas)" -ForegroundColor Red }
    }
    if ($null -eq $script:CacheToken.Certificados) { $script:CacheToken.Certificados = @(Certificados-NoToken) }
    foreach ($cert in $script:CacheToken.Certificados) {
        $nome = ($cert.GetNameInfo("SimpleName", $false) -split ':')[0]
        $vence = $cert.NotAfter.ToString('dd/MM/yyyy')
        if ($cert.NotAfter -lt (Get-Date)) { Write-Host "   Certificado: $nome - VENCIDO em $vence" -ForegroundColor Red }
        else { Write-Host "   Certificado: $nome - vale ate $vence" -ForegroundColor Gray }
    }
}

# Certificados ICP-Brasil cuja chave esta no token conectado AGORA.
# O Windows guarda os certificados de todo token que ja foi usado na maquina; aqui so
# entram os que tem a chave presente (perguntado em modo silencioso: sem janela, sem PIN).
function Certificados-NoToken {
    $todos = @(Get-ChildItem Cert:\CurrentUser\My -ErrorAction SilentlyContinue |
        Where-Object { $_.Issuer -match "ICP-Brasil" -and $_.HasPrivateKey })
    if (-not ('KitTI.Cartao' -as [type])) { return @() }
    return @($todos | Where-Object { try { [KitTI.Cartao]::ChavePresente($_.Handle) } catch { $false } } | Sort-Object NotAfter -Descending)
}

function Ler-Opcao($validas) {
    while ($true) {
        $op = (Read-Host "   Escolha uma opcao").Trim().ToUpper()
        if ($validas -contains $op) { return $op }
        Write-Host "   Opcao invalida. Digite: $($validas -join ', ')" -ForegroundColor Yellow
    }
}

function Pausar {
    Write-Host ""
    Read-Host "   Pressione Enter para voltar ao menu" | Out-Null
}

function Titulo($texto) {
    Write-Host ""
    Write-Host "=== $texto ===" -ForegroundColor Cyan
}


