# Enviar arquivo(s) ou pasta(s) pro A15 (pasta ~/drive)
# Uso 1: clique duplo no enviar-pro-a15.bat e escolha no seletor do Explorer.
# Uso 2 (botao direito): Win+R > shell:sendto > cole um atalho do .bat la.
#        Ai e botao direito no arquivo > Enviar para > enviar-pro-a15,
#        e ele manda direto, sem abrir seletor.
# Requer o atalho "a15" no ~/.ssh/config do Windows (ssh a15).

if ($args.Count -gt 0) {
    # Veio do "Enviar para" (ou arrastando pra cima do .bat): usa o que foi clicado
    $arquivos = @($args)
} else {
    Add-Type -AssemblyName System.Windows.Forms
    $dialog = New-Object System.Windows.Forms.OpenFileDialog
    $dialog.Title = "Escolha o(s) arquivo(s) pra enviar pro A15"
    $dialog.Multiselect = $true
    $dialog.InitialDirectory = [Environment]::GetFolderPath("MyDocuments")

    if ($dialog.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) {
        exit
    }
    $arquivos = @($dialog.FileNames)
}

# Garante que a pasta de destino existe no A15
& ssh a15 "mkdir -p ~/drive"
if ($LASTEXITCODE -ne 0) {
    Write-Host "Nao consegui falar com o A15. Confere se ele ta ligado e na rede (ou Tailscale ativo)." -ForegroundColor Red
    Read-Host "Aperta Enter pra fechar"
    exit
}

$falhas = 0
foreach ($arquivo in $arquivos) {
    Write-Host "Enviando $arquivo ..." -ForegroundColor Cyan
    & scp -r $arquivo "a15:~/drive/"
    if ($LASTEXITCODE -ne 0) { $falhas++ }
}

if ($falhas -eq 0) {
    Write-Host "Pronto! No A15, pasta ~/drive." -ForegroundColor Green
} else {
    Write-Host "Deu erro em $falhas item(ns). Confere se o A15 ta ligado e na rede (ou Tailscale ativo)." -ForegroundColor Red
}

Write-Host ""
Read-Host "Aperta Enter pra fechar"
