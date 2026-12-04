#!/bin/bash
# Certificado em nuvem (RemoteID/Certisign) no Linux Mint, para o e-SAJ.
#   bash instalar.sh             instala tudo
#   bash instalar.sh --conferir  so confere (nao muda nada, nao assina, nao pede senha)
#   bash instalar.sh --ajustes   so refaz os ajustes (assinatura, video, limpeza) e os icones
# Rodar como usuario comum, SEM sudo. A senha pedida aqui e a do computador.
# Pode rodar de novo: o que ja estiver certo nao e baixado outra vez.
set -Eeuo pipefail
trap 'echo; echo "PAROU por erro na linha $LINENO. Nada de senha ou certificado foi alterado. Corrija o erro acima e rode de novo."' ERR
AQUI="$(dirname "$(readlink -f "$0")")"
APP=dev.lukakuuhaku.Ancora
DRV=dev.lukakuuhaku.Ancora.Driver.RemoteID
BASE=runtime/org.gnome.Platform/x86_64/51
# Versoes exatas que funcionaram (nao atualizar sem testar no e-SAJ):
APP_COMMIT=ce4e1e01fc7e6991b8798cb9cb602cd98a22effb9581d0b5d1421859fc36a0fa
DRV_COMMIT=52379accad845f5a67e2b081692a6328be6603bccd637eba44375ad71351b384
BASE_COMMIT=b0baa6512906adf195d93546b516daf5a0e4dbe0bacb57316905b176c860564a
WS_VERSAO=2.15.0
WS_URL=https://websigner.softplan.com.br/Downloads/2.15.0/setup-deb-64
WS_SHA=04fa41e962d91e4d7337f4707479437bf660f19057fac63829fb46784ee08289
LIB=/usr/lib/x86_64-linux-gnu/libp11-kit.so.0
PROXY=/usr/lib/x86_64-linux-gnu/p11-kit-proxy.so
DIR="$HOME/.local/share/ancora-p11kit-sistema"
ANTIGO="$HOME/.local/share/ancora-p11kit-025"   # versao anterior deste instalador

para() { trap - ERR; echo "ERRO: $1"; exit 1; }
[ "$(id -u)" != 0 ] || para "rode sem sudo: bash instalar.sh"
[ "$(uname -m)" = x86_64 ] || para "so funciona em PC de 64 bits (x86_64)."
command -v dpkg-query >/dev/null && command -v apt-get >/dev/null || para "feito para Linux Mint/Ubuntu (apt)."

tem_pacote() { dpkg-query -W -f '${Status}' "$1" 2>/dev/null | grep -q 'ok installed'; }
commit_de() { flatpak info --user --show-commit "$1" 2>/dev/null || true; }

pacotes() {
  local falta=() p
  for p in flatpak p11-kit p11-kit-modules libnss3-tools python3 curl ca-certificates; do
    tem_pacote "$p" || falta+=("$p")
  done
  [ ${#falta[@]} -gt 0 ] || { echo "Pacotes do Mint: ja instalados."; return 0; }
  echo "Instalando: ${falta[*]} (digite a senha do computador se pedir)"
  sudo apt-get update
  sudo apt-get install -y "${falta[@]}"
}

base() {
  flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
  # Ja instalada: fica como esta (nunca volta para versao antiga). Os ajustes abaixo deixam o
  # Ancora independente do p11-kit e do video da base, entao atualizar a base nao quebra a assinatura.
  if [ -n "$(commit_de "$BASE")" ]; then echo "Base GNOME: ja instalada."; return 0; fi
  flatpak install --user -y flathub "$BASE"
  [ "$(commit_de "$BASE")" = "$BASE_COMMIT" ] || flatpak update --user -y --commit="$BASE_COMMIT" "$BASE"
  [ "$(commit_de "$BASE")" = "$BASE_COMMIT" ] || para "a base GNOME nao ficou na versao testada."
  echo "Base GNOME: versao testada."
}

copia() { # nome  commit  arquivo
  if [ "$(commit_de "$1")" != "$2" ]; then
    flatpak install --user -y --reinstall "$AQUI/copias/$3"
  fi
  [ "$(commit_de "$1")" = "$2" ] || para "$1 nao ficou na versao certa."
  echo "$1: versao certa."
}

programas() {
  (cd "$AQUI/copias" && sha256sum -c --quiet SHA256SUMS) || para "copia danificada: baixe o projeto de novo."
  copia "$APP" "$APP_COMMIT" Ancora-0.1.0.flatpak
  copia "$DRV" "$DRV_COMMIT" RemoteID-0.4.0.flatpak
  # Versoes congeladas: o Flatpak nao atualiza estes dois.
  for r in "$APP" "$DRV"; do
    flatpak mask --user | grep -qF "$r/" || flatpak mask --user "$r//"
  done
  # A base tambem fica congelada quando so o Ancora a usa (outros programas precisam das atualizacoes dela).
  if flatpak list --user --app --columns=application,runtime | grep -F 'org.gnome.Platform/x86_64/51' | grep -qv "^$APP"; then
    echo "Base GNOME: outros programas tambem usam, entao ela continua recebendo atualizacoes."
  else
    flatpak mask --user | grep -qF 'org.gnome.Platform//51' || flatpak mask --user 'org.gnome.Platform//51'
    echo "Base GNOME: congelada."
  fi
}

websigner() {
  local v t
  v="$(dpkg-query -W -f '${Version}' softplan-websigner 2>/dev/null || true)"
  if tem_pacote softplan-websigner && dpkg --compare-versions "$v" ge "$WS_VERSAO"; then
    echo "Programa Web Signer: ja instalado ($v)."; return 0
  fi
  t="$(mktemp -d)"; chmod 755 "$t"
  # O site da Softplan nao envia o certificado intermediario. Ele vai junto aqui, e a
  # verificacao de seguranca continua LIGADA (nunca usar curl -k).
  cat /etc/ssl/certs/ca-certificates.crt "$AQUI/ThawteTLSRSACAG1.pem" > "$t/ca.pem"
  echo "Baixando o Web Signer do site oficial da Softplan (47 MB)..."
  curl -fL --retry 3 --proto '=https' --cacert "$t/ca.pem" -o "$t/websigner.deb" "$WS_URL"
  echo "$WS_SHA  $t/websigner.deb" | sha256sum -c --quiet ||
    para "o site da Softplan entregou um arquivo diferente da versao $WS_VERSAO testada. Nao foi instalado."
  chmod 644 "$t/websigner.deb"
  sudo apt-get install -y "$t/websigner.deb"
  rm -rf -- "${t:?}"
  echo "Programa Web Signer: instalado."
}

ajustes() {
  local o
  # 1) Assinatura. O navegador (Web Signer) e o Ancora conversam por um "tradutor", o p11-kit.
  #    Se as duas pontas tiverem versoes diferentes, a assinatura falha (o p11-kit 0.25 do Mint
  #    manda 4 bytes a mais e o 0.26 do Ancora le a chave errada: CKR_KEY_HANDLE_INVALID).
  #    O Ancora passa a usar o arquivo do proprio sistema, entao as duas pontas sao sempre iguais,
  #    mesmo depois de atualizar o Mint ou a base GNOME.
  mkdir -p "$DIR"
  ln -sfn "/run/host$LIB" "$DIR/libp11-kit.so.0"
  o="$(flatpak override --user --show "$APP")"
  if grep -qF "$ANTIGO" <<<"$o"; then flatpak override --user --nofilesystem="$ANTIGO" "$APP"; fi
  rm -f "$ANTIGO/libp11-kit.so.0"; [ ! -d "$ANTIGO" ] || rmdir "$ANTIGO" 2>/dev/null || true
  flatpak override --user --filesystem=host-os:ro --filesystem="$DIR:ro" --env=LD_LIBRARY_PATH="$DIR" "$APP"
  echo "Ajuste da assinatura: o Ancora usa o p11-kit do sistema."
  # 2) Video. Com placa NVIDIA, atualizar o driver deixava a janela do Ancora sem abrir.
  #    A janela passa a ser desenhada sem a placa de video (e simples, nao fica lenta).
  flatpak override --user --env=GDK_DISABLE=gl,vulkan --env=GSK_RENDERER=cairo "$APP"
  echo "Ajuste de video: a janela nao depende do driver da placa."
  # 3) Autorizacao vencida. Defeito do RemoteID: depois de mais de 24 h sem assinar, ele reenvia
  #    a autorizacao vencida e toda assinatura falha sem pedir o e-Token. A limpeza apaga
  #    autorizacoes com mais de 15 min, ao entrar no computador e a cada hora.
  install -D -m 755 "$AQUI/limpeza/ancora-limpar-sessao" "$HOME/.local/bin/ancora-limpar-sessao"
  install -D -m 644 -t "$HOME/.config/systemd/user" \
    "$AQUI/limpeza/ancora-limpar-sessao.service" "$AQUI/limpeza/ancora-limpar-sessao.timer"
  systemctl --user daemon-reload
  systemctl --user enable --now ancora-limpar-sessao.timer
  echo "Limpeza da autorizacao vencida: ligada (ao entrar e a cada hora)."
  mkdir -p "$HOME/.local/share/applications" "$HOME/.config/autostart"
  install -m 644 "$AQUI/atalhos/$APP.desktop" "$AQUI/atalhos/ancora-encerrar.desktop" "$HOME/.local/share/applications/"
  install -m 644 "$AQUI/atalhos/autostart-desligado.desktop" "$HOME/.config/autostart/$APP.desktop"
  echo "Icones no menu Escritorio: prontos. O Ancora nao abre sozinho."
}

conferir() {
  trap - ERR
  local n=0 p pai o u
  ok() { echo "OK:    $1"; }
  ruim() { echo "FALTA: $1"; n=$((n+1)); }
  for p in flatpak p11-kit p11-kit-modules libnss3-tools python3 curl ca-certificates; do
    tem_pacote "$p" || ruim "pacote $p (rode: bash instalar.sh)"
  done
  if [ -e "$PROXY" ]; then ok "caminho do Web Signer existe ($PROXY)"; else ruim "arquivo $PROXY"; fi
  if [ -n "$(commit_de "$BASE")" ]; then ok "base GNOME"; else ruim "base GNOME (rode: bash instalar.sh)"; fi
  if [ "$(commit_de "$APP")" = "$APP_COMMIT" ]; then ok "Ancora 0.1.0"; else ruim "Ancora 0.1.0 (rode: bash instalar.sh)"; fi
  if [ "$(commit_de "$DRV")" = "$DRV_COMMIT" ]; then ok "RemoteID 0.4.0"; else ruim "RemoteID 0.4.0 (rode: bash instalar.sh)"; fi
  if tem_pacote softplan-websigner; then ok "programa Web Signer"; else ruim "programa Web Signer (rode: bash instalar.sh)"; fi
  o="$(flatpak override --user --show "$APP" 2>/dev/null || true)"
  if [ "$(readlink "$DIR/libp11-kit.so.0")" = "/run/host$LIB" ] && grep -qF "LD_LIBRARY_PATH=$DIR" <<<"$o" &&
     grep -qF 'host-os:ro' <<<"$o"; then ok "ajuste da assinatura"
  else ruim "ajuste da assinatura (rode: bash instalar.sh --ajustes, Ancora encerrar, abra o Ancora e reabra os navegadores)"; fi
  if grep -qF 'GDK_DISABLE=gl,vulkan' <<<"$o" && grep -qF 'GSK_RENDERER=cairo' <<<"$o"; then ok "ajuste de video"
  else ruim "ajuste de video (rode: bash instalar.sh --ajustes)"; fi
  if [ -x "$HOME/.local/bin/ancora-limpar-sessao" ] && systemctl --user is-active --quiet ancora-limpar-sessao.timer; then
    ok "limpeza da autorizacao vencida"; else ruim "limpeza da autorizacao vencida (rode: bash instalar.sh --ajustes)"; fi
  # O servico do Ancora (p11-kit server) roda dentro de um envoltorio com o mesmo nome: basta um ter o arquivo.
  u=""
  for p in $(pgrep -f 'ancora/remoteid --provider' || true); do
    u=outro
    if grep -qF "/run/host$LIB" "/proc/$p/maps" 2>/dev/null; then u=sistema; break; fi
  done
  case "$u" in
    sistema) ok "o Ancora aberto usa o p11-kit do sistema" ;;
    outro) ruim "o Ancora aberto usa outro p11-kit (use Ancora encerrar, abra o Ancora e reabra os navegadores)" ;;
  esac
  if [ -f "$HOME/.local/share/applications/ancora-encerrar.desktop" ] &&
     [ -f "$HOME/.local/share/applications/$APP.desktop" ]; then
    ok "icones"; else ruim "icones (rode: bash instalar.sh --ajustes)"; fi
  if [ -S "${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/ancora/remoteid" ]; then
    /usr/bin/python3 -I "$AQUI/testar-chave.py" || n=$((n+1))
  else ruim "Ancora aberto, com a conta conectada (passos 2 e 3 do guia)"; fi
  # Processo antigo do Web Signer pode continuar aberto sem o caminho: so o "OK" vale como prova.
  for p in $(pgrep -x websigner || true); do
    if grep -q 'libp11-kit' "/proc/$p/maps" 2>/dev/null; then
      pai="$(ps -o comm= -p "$(ps -o ppid= -p "$p" | tr -d ' ')" 2>/dev/null || echo navegador)"
      echo "OK:    o Web Signer do $pai carregou o caminho da nuvem"
    fi
  done
  echo "Confira tambem, em CADA navegador, se o caminho esta na lista do Web Signer, com a lixeira (passo 6)."
  if [ "$n" = 0 ]; then echo "Tudo certo."; else echo "$n item(ns) para resolver."; return 1; fi
}

case "${1:-}" in
  --conferir) conferir ;;
  --ajustes) ajustes; echo "Agora: feche os navegadores, use 'Ancora encerrar' e abra o Ancora de novo." ;;
  "") pacotes; base; programas; websigner; ajustes
      echo; echo "PROGRAMAS INSTALADOS. Continue no passo 2 do guia: $AQUI/README.md" ;;
  *) echo "Uso: bash instalar.sh [--conferir|--ajustes]"; exit 2 ;;
esac
