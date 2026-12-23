#!/bin/bash
# Aplica acessibilidade (Orca em pt-BR) sobre o perfil archiso do DelayOS
set -e
P=profile
# Pacotes: leitor de tela e voz em portugues
cat >> $P/packages.x86_64 <<'EOF'

## Acessibilidade (DelayOS Acessivel)
orca
speech-dispatcher
espeak-ng
at-spi2-core
brltty
EOF
# Idioma padrao pt-BR
echo "LANG=pt_BR.UTF-8" > $P/airootfs/etc/locale.conf
# Reativar modulo screenreader do KDE (atalho liga/desliga Orca)
sed -i '/\[Module-screenreader\]/,/^$/{s/autoload=false/autoload=true/}' $P/airootfs/etc/xdg/kded5rc || true
# Orca ligando sozinho na sessao (skel = todo usuario novo e live)
mkdir -p $P/airootfs/etc/skel/.config/autostart $P/airootfs/etc/skel/.local/share/orca
cat > $P/airootfs/etc/skel/.config/autostart/orca.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=Orca Leitor de Tela
Exec=orca --replace
X-KDE-autostart-phase=1
EOF
# Config do Orca: voz pt-BR via speech-dispatcher/espeak-ng
cat > $P/airootfs/etc/skel/.local/share/orca/user-settings.conf <<'EOF'
[general]
enableSpeech = true
enableBraille = false
speechServerFactory = speechdispatcherfactory
speechServerInfo = default
voices = {"default": {"established": true, "family": {"name": "Portuguese (Brazil)", "lang": "pt", "dialect": "BR"}, "rate": 50, "pitch": 5.0, "volume": 10}}
EOF
# Correcao da checagem de links quebrados do build.sh (execucao #2, 2026-12-22):
# links dentro de /run (ex.: /run/varlink/registry/io.systemd.* -> ../../systemd/...)
# apontam para alvos que so existem com o sistema rodando, pois /run e tmpfs
# recriado na inicializacao. A checagem do upstream libera pelo alvo
# (/run/*, ../run/*), mas nao pelo caminho do link, e abortava a ISO.
# Liberar tambem links cujo caminho esteja em /run/.
if grep -q 'case $l in /usr/share/delayos/recovery/image' build.sh; then
  sed -i 's|case $l in /usr/share/delayos/recovery/image|case $l in /run/*\|/usr/share/delayos/recovery/image|' build.sh
  grep -q 'case $l in /run/\*' build.sh && echo "build.sh: links em /run liberados na checagem."
else
  echo "AVISO: padrao da checagem de links nao encontrado no build.sh (upstream mudou?)."
fi
echo "Acessibilidade aplicada."
