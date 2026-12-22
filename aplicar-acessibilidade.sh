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
echo "Acessibilidade aplicada."
