# Baixar arquivo(s) ou pasta(s) do A15 (pasta ~/drive) escolhendo de uma lista
# Uso: clique duplo no baixar-do-a15.bat, digite o numero (ou varios, separados
#      por virgula, ou 0 pra todos) e escolha a pasta de destino.
# Requer o atalho "a15" no ~/.ssh/config do Windows (ssh a15).

Add-Type -AssemblyName System.Windows.Forms

Write-Host "Buscando arquivos no A15 (~/drive)..." -ForegroundColor Cyan
$lista = & ssh a15 "ls -1 ~/drive"
if ($LASTEXITCODE -ne 0) {
    Write-Host "Nao consegui falar com o A15. Confere se ele ta ligado e na rede (ou Tailscale ativo)." -ForegroundColor Red
    Read-Host "Aperta Enter pra fechar"
    exit
}

$arquivos = @($lista | Where-Object { $_ -ne "" })
if ($arquivos.Count -eq 0) {
    Write-Host "A pasta ~/drive do A15 ta vazia." -ForegroundColor Yellow
    Read-Host "Aperta Enter pra fechar"
    exit
}

Write-Host ""
for ($i = 0; $i -lt $arquivos.Count; $i++) {
    Write-Host ("  {0,3} - {1}" -f ($i + 1), $arquivos[$i])
}
Write-Host ""

$escolha = Read-Host "Numero do arquivo pra baixar (varios: 1,3,5 | todos: 0)"
if ([string]::IsNullOrWhiteSpace($escolha)) { exit }

if ($escolha.Trim() -eq "0") {
    $selecionados = $arquivos
} else {
    $selecionados = @()
    foreach ($parte in $escolha.Split(",")) {
        $n = 0
        if ([int]::TryParse($parte.Trim(), [ref]$n) -and $n -ge 1 -and $n -le $arquivos.Count) {
            $selecionados += $arquivos[$n - 1]
        }
    }
}

if ($selecionados.Count -eq 0) {
    Write-Host "Nenhum numero valido." -ForegroundColor Red
    Read-Host "Aperta Enter pra fechar"
    exit
}

$dialog = New-Object System.Windows.Forms.FolderBrowserDialog
$dialog.Description = "Onde salvar o(s) arquivo(s) baixado(s) do A15?"
$dialog.SelectedPath = [Environment]::GetFolderPath("MyDocuments")

if ($dialog.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) {
    exit
}

$destino = $dialog.SelectedPath
$falhas = 0
foreach ($arquivo in $selecionados) {
    Write-Host "Baixando $arquivo..." -ForegroundColor Cyan
    # Sem aspas no caminho remoto: o scp do Windows usa SFTP e trata
    # aspas como parte do nome do arquivo. Espaco no nome funciona
    # porque o argumento inteiro vai entre aspas pro PowerShell.
    & scp -r "a15:~/drive/$arquivo" "$destino\"
    if ($LASTEXITCODE -ne 0) { $falhas++ }
}

if ($falhas -eq 0) {
    Write-Host "Pronto! Salvo em $destino" -ForegroundColor Green
} else {
    Write-Host "Deu erro em $falhas download(s)." -ForegroundColor Red
}

Write-Host ""
Read-Host "Aperta Enter pra fechar"
