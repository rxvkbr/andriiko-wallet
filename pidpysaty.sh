#!/bin/bash
# Підписує картки для Apple Wallet твоїм сертифікатом розробника.
# Signs Apple Wallet cards with your own developer certificate.
#
# Бере картки з теки kartky/ і архіви *.pass.zip із Завантажень.
# Ключ лишається тільки на цьому Mac, скрипт нікуди його не надсилає.
# The private key stays on this Mac; the script never sends it anywhere.
#
#   bash pidpysaty.sh                     усі картки / all cards
#   bash pidpysaty.sh шлях/pass.cer       з певним сертифікатом / a given certificate
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
STORE="$HOME/.andriiko-wallet"
DL="$HOME/Downloads"
CARDS="$HERE/kartky"
KEY="$STORE/pass.key"
PEM="$STORE/pass.pem"
CSR="$HERE/zapyt.certSigningRequest"
umask 077
mkdir -p "$STORE" "$CARDS"

say() { printf '%s\n%s\n\n' "$1" "$2"; }
opens() { if command -v open >/dev/null 2>&1; then open "$@"; fi; }

# ── 1. Картки, які щойно завантажено зі сторінки ──
ls -tr "$DL"/*.pass*.zip 2>/dev/null | while IFS= read -r Z; do
  unzip -qo "$Z" '*.pass/pass.json' '*.pass/*.png' -d "$CARDS" 2>/dev/null || true
done
# Safari розпаковує архів сам, тоді в Завантаженнях лежить тека
for D in "$DL"/*.pass; do
  if [ -f "$D/pass.json" ] && grep -q '__PASS_ID__' "$D/pass.json"; then
    mkdir -p "$CARDS/$(basename "$D")"
    cp "$D"/pass.json "$D"/*.png "$CARDS/$(basename "$D")/"
  fi
done

FOUND=""
for D in "$CARDS"/*.pass; do if [ -f "$D/pass.json" ]; then FOUND=1; fi; done
if [ -z "$FOUND" ]; then
  say "Карток ще нема. Зроби свою на сторінці, яка зараз відкриється, і запусти скрипт ще раз." \
      "No cards yet. Make yours on the page that opens now, then run this script again."
  opens "$HERE/index.html"
  exit 0
fi

# ── 2. Ключ і сертифікат ──
if [ ! -f "$KEY" ]; then openssl genrsa -out "$KEY" 2048 2>/dev/null; fi
KEYMOD="$(openssl rsa -in "$KEY" -noout -modulus 2>/dev/null)"

# try_cer ФАЙЛ: бере сертифікат, якщо його зроблено з нашого ключа
try_cer() {
  [ -f "$1" ] || return 1
  openssl x509 -inform DER -in "$1" -out "$STORE/new.pem" 2>/dev/null ||
    openssl x509 -in "$1" -out "$STORE/new.pem" 2>/dev/null || return 1
  [ "$(openssl x509 -in "$STORE/new.pem" -noout -modulus)" = "$KEYMOD" ] || return 1
  openssl x509 -in "$STORE/new.pem" -noout -checkend 0 >/dev/null 2>&1 || return 1
  mv -f "$STORE/new.pem" "$PEM"
}

OK=""
if [ $# -gt 0 ]; then
  if try_cer "$1"; then OK=1; else
    say "Цей сертифікат не підходить: він прострочений або зроблений не з нашого запиту." \
        "This certificate doesn't fit: it has expired or wasn't made from our request."
    exit 1
  fi
else
  while IFS= read -r C; do
    if [ -n "$C" ] && try_cer "$C"; then OK=1; break; fi
  done <<EOF
$(ls -t "$DL"/pass*.cer 2>/dev/null || true)
EOF
  if [ -z "$OK" ] && try_cer "$PEM"; then OK=1; fi
fi

if [ -z "$OK" ]; then
  openssl req -new -key "$KEY" -subj "/CN=Wallet Pass" -out "$CSR"
  cat <<EOF
Потрібен сертифікат для карток, один на всі твої картки.
Сторінка Apple зараз відкриється, а поруч зі скриптом лежить файл запиту.

  1. Вибери Pass Type ID Certificate і натисни Continue.
  2. Створи Pass Type ID, наприклад pass.com.tvoie-imia.kartka
  3. Завантаж туди файл zapyt.certSigningRequest
  4. Натисни Download. Файл pass.cer ляже в Завантаження, відкривати його не треба.
  5. Запусти цей скрипт ще раз.

You need a pass certificate, one for all your cards.
Apple's page opens now, and the request file is next to this script.

  1. Choose Pass Type ID Certificate and press Continue.
  2. Create a Pass Type ID, for example pass.com.your-name.card
  3. Upload the file zapyt.certSigningRequest
  4. Press Download. pass.cer lands in Downloads; there is no need to open it.
  5. Run this script again.
EOF
  opens -R "$CSR"
  opens "https://developer.apple.com/account/resources/certificates/add"
  exit 0
fi

SUBJ="$(openssl x509 -in "$PEM" -noout -subject -nameopt RFC2253)"
PASS_ID="$(printf '%s' "$SUBJ" | sed -n 's/.*CN=Pass Type ID: \([A-Za-z0-9.-]*\).*/\1/p')"
TEAM_ID="$(printf '%s' "$SUBJ" | sed -n 's/.*OU=\([A-Z0-9]*\).*/\1/p')"
if [ -z "$PASS_ID" ] || [ -z "$TEAM_ID" ]; then
  say "Це сертифікат іншого типу. Потрібен саме Pass Type ID Certificate." \
      "This is another kind of certificate. You need a Pass Type ID Certificate."
  exit 1
fi

# Проміжний сертифікат Apple того покоління, яким підписано твій (G4 тощо)
GEN="$(openssl x509 -in "$PEM" -noout -issuer -nameopt RFC2253 | sed -n 's/.*OU=\(G[0-9]*\).*/\1/p')"
GEN="${GEN:-G4}"
WWDR="$STORE/wwdr-$GEN.pem"
if [ ! -s "$WWDR" ]; then
  curl -fsS "https://www.apple.com/certificateauthority/AppleWWDRCA$GEN.cer" -o "$STORE/wwdr.cer"
  openssl x509 -inform DER -in "$STORE/wwdr.cer" -out "$WWDR"
fi

# ── 3. Підпис ──
WORK=""
trap '[ -z "$WORK" ] || rm -rf "$WORK"' EXIT
LAST=""
for D in "$CARDS"/*.pass; do
  [ -f "$D/pass.json" ] || continue
  NAME="$(basename "$D" .pass)"
  WORK="$(mktemp -d)"
  mkdir "$WORK/p"
  cp "$D"/*.png "$WORK/p/"
  sed -e "s/__PASS_ID__/$PASS_ID/" -e "s/__TEAM_ID__/$TEAM_ID/" "$D/pass.json" > "$WORK/p/pass.json"
  (
    cd "$WORK/p"
    SEP="{"
    for F in *; do
      printf '%s"%s":"%s"' "$SEP" "$F" "$(shasum -a 1 "$F" | cut -d' ' -f1)"
      SEP=","
    done > ../manifest.json
    printf '}' >> ../manifest.json
    mv ../manifest.json manifest.json
    openssl smime -sign -binary -signer "$PEM" -inkey "$KEY" -certfile "$WWDR" \
      -in manifest.json -out signature -outform DER
    zip -q -X ../card.zip ./*
  )
  mv -f "$WORK/card.zip" "$CARDS/$NAME.pkpass"
  rm -rf "$WORK"
  WORK=""
  LAST="$CARDS/$NAME.pkpass"
  echo "Готово / Done: kartky/$NAME.pkpass"
done

echo
say "Передай файли на iPhone через AirDrop і натисни «Додати»." \
    "Send the files to your iPhone with AirDrop and tap Add."
opens -R "$LAST"
