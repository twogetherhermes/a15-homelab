# A15 Homelab — celular velho virando servidor caseiro

Scripts e configurações de um mini servidor caseiro rodando num Galaxy A15 (8 GB RAM) antigo, sem root: Jellyfin, qBittorrent, Syncthing, File Browser e SSH, acessíveis na rede local e via Tailscale. Este repo é a receita de reconstrução do homelab — e o material de apoio do vídeo onde conto como ele foi montado.

Snapshot inicial: 2026-12-10. Atualizado em 2026-12-12 (File Browser + caixa de troca `~/drive`) e 2026-12-13 (lição das notificações).

## Arquitetura

- **Base**: Termux + Termux:Boot (F-Droid, nunca Play Store), bateria sem restrição, proteção de bateria 80–85%
- **Acesso**: SSH na porta 8022, Tailscale com VPN sempre ativa (sem "bloquear conexões sem VPN")
- **Rede**: IP reservado no modem via DHCP Binding, usando o MAC do aparelho (não o aleatório)
- **Debian via proot-distro** para ferramentas só-Linux (opencode, qBittorrent, Jellyfin, ClamAV). Docker não funciona via proot.
- **Sem root** (decisão consciente: Knox, apps de banco)

## Serviços

| Serviço | Porta | Observações |
|---|---|---|
| SSH (Termux) | 8022 | acesso local e via Tailscale |
| Jellyfin | 8096 | direct play apenas (sem transcodificação); daemon reinicia em 10 s se cair |
| qBittorrent (WebUI) | 8080 | downloads em `~/downloads`, mesma pasta da biblioteca do Jellyfin |
| Syncthing-Fork | 8384 | backup de fotos do celular principal; GUI liberada em `0.0.0.0:8384` |
| File Browser | 8082 | interface web tipo Drive, serve **só** `~/drive` (~16 MB RAM); login próprio, usuários/permissões por pasta; volta no boot |
| opencode | — | wrapper em `wrappers/opencode`, roda no Debian/proot |
| ClamAV | — | sob demanda (`clamscan arquivo`), sem daemon; base atualizada semanalmente |

## Conteúdo deste repo

- `boot/` — scripts do Termux:Boot (`~/.termux/boot/`)
- `scripts/` — daemon e inicialização do Jellyfin (`~/projetos/`)
- `wrappers/` — atalhos do Termux (`$PREFIX/bin/opencode`, `$PREFIX/bin/clamscan`)
- `termux-packages.txt` — pacotes instalados no Termux
- `windows/` — scripts do PC pra caixa de troca manual `~/drive` (enviar/baixar via scp, sem sincronização automática; requer o atalho `ssh a15` no Windows)

## Lições aprendidas (não repetir os erros)

1. **Nada de condições de execução no Syncthing do servidor**: a exigência de Wi-Fi trava a sincronização porque o Tailscale (VPN sempre ativa) faz o Android enxergar a conexão como VPN, não Wi-Fi. Condições só no celular que envia.
2. **Pasta de fotos mão única**: celular principal "somente enviar", servidor "somente receber" com versionamento ligado.
3. **Reserva DHCP no modem > IP fixo no aparelho**: o modem manda no endereço, sem conflito.
4. **Após reboot, desbloquear o aparelho uma vez com o PIN** para os scripts de boot rodarem.
5. **Apagar mídia no Jellyfin apaga o arquivo do disco** — sem lixeira. Remover o torrent antes, se ainda estiver semeando.
6. **Caixa de troca `~/drive` é manual de propósito**: só entra/sai arquivo quando o dono manda ativamente (scripts do Windows ou File Browser). Não é sincronização — o Syncthing de fotos é outra pasta/fluxo.
7. **scp do Windows (SFTP) trata aspas simples no caminho remoto como parte do nome do arquivo** — nome com espaço funciona sem elas, porque o argumento inteiro já vai entre aspas pro PowerShell. Foi o tropeço do script de baixar em 2026-12-12.
8. **Notificações ativas em todos os apps do homelab** (Termux, Termux:Boot, Tailscale, Syncthing-Fork): serviço em primeiro plano sem notificação pode ser morto pelo Android — em 2026-12-13 o servidor sumiu do painel/SSH depois de mexer nas permissões de notificação, e o Syncthing só voltou após reativá-las e reabrir o app. Notificação ligada + bateria sem restrição são infraestrutura.
9. Legendas para o Jellyfin: `<nome do filme>.pt-BR.srt` na mesma pasta, codificação UTF-8.

## O que NÃO está aqui (de propósito)

Senhas, chaves SSH, tokens e dados dos serviços (biblioteca do Jellyfin, torrents, fotos, banco/usuários do File Browser). Só scripts e a receita de reconstrução — ao restaurar, recriar o usuário do File Browser e apontar o serviço só pra `~/drive` na porta 8082.
