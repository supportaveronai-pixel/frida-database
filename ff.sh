#!/system/bin/sh
# FF MAX NATIVE OVERLAY — ELF arm64 DimzPro-style (tanpa Frida, tanpa install APK)
PKG="com.dts.freefiremax"
BIN="/data/local/tmp/ffmax_native"
KEYFILE="/data/local/tmp/.ff_key"
EXPFILE="/data/local/tmp/.ff_expires"
CDN="https://cdn.jsdelivr.net/gh/supportaveronai-pixel/frida-database@main"
RAW="https://raw.githubusercontent.com/supportaveronai-pixel/frida-database/main"
STATIC="https://cdn.statically.io/gh/supportaveronai-pixel/frida-database/main"
GITHACK="https://raw.githack.com/supportaveronai-pixel/frida-database/main"
R="\033[1;31m"; G="\033[1;32m"; Y="\033[1;33m"; C="\033[1;36m"; W="\033[1;37m"; N="\033[0m"
line(){ echo "${C}────────────────────────────────────${N}"; }
box(){ echo; line; echo "  $1"; line; }

fetch_file(){
  out="$1"; shift
  for attempt in 1 2; do
    for u in "$@"; do
      if command -v curl >/dev/null 2>&1 && curl -fsSL -m ${FETCH_T:-90} -A "Mozilla/5.0" -o "$out" "$u" 2>/dev/null && [ -s "$out" ]; then return 0; fi
      if command -v wget >/dev/null 2>&1 && wget -q -T ${FETCH_T:-90} -U "Mozilla/5.0" -O "$out" "$u" 2>/dev/null && [ -s "$out" ]; then return 0; fi
      if command -v busybox >/dev/null 2>&1 && busybox wget -q -T ${FETCH_T:-90} -U "Mozilla/5.0" -O "$out" "$u" 2>/dev/null && [ -s "$out" ]; then return 0; fi
    done
    sleep 2
  done
  return 1
}

# ---------- TAHAP 1 ----------
box "${Y}[ TAHAP 1 / 3 ]  MENGAKTIFKAN...${N}"
echo "  ${W}• Cek akses root${N}"
if [ "$(id -u)" = "0" ]; then echo "    ${G}✓ Root aktif (uid=0)${N}"; ROOT=1
elif command -v su >/dev/null 2>&1 && su -c "echo ok" >/dev/null 2>&1; then echo "    ${G}✓ Root via su${N}"; ROOT=1
else echo "    ${Y}! Root tidak aktif — jalankan ulang dengan root${N}"; ROOT=0; fi
if [ "$ROOT" != "1" ]; then echo "  ${R}✗ Cheat native butuh root${N}"; exit 1; fi

echo "  ${W}• Cek Free Fire MAX${N}"
if pm list packages 2>/dev/null | grep -q "$PKG"; then echo "    ${G}✓ $PKG terpasang${N}"; else echo "    ${R}✗ $PKG tidak ditemukan${N}"; exit 1; fi

echo "  ${W}• Menyiapkan native overlay (ELF arm64, ringan)...${N}"
chmod 755 "$BIN" 2>/dev/null
BVER=$("$BIN" -v 2>/dev/null | tr -d '\r\n')
if [ "$BVER" != "ffnative_ver_1.0.21" ]; then
  echo "    ${W}• Mengunduh ffmax_native v1.0.21 (target 4739544 bytes)...${N}"
  OKV=0
  for attempt in 1 2 3 4 5; do
    NOWQ=$(date +%s)
    for u in "$RAW/ffmax_native?cb=${NOWQ}${attempt}" "$GITHACK/ffmax_native?cb=${NOWQ}${attempt}" "$CDN/ffmax_native?cb=${NOWQ}${attempt}" "$STATIC/ffmax_native?cb=${NOWQ}${attempt}" "https://github.com/supportaveronai-pixel/frida-database/raw/main/ffmax_native?cb=${NOWQ}${attempt}"; do
      rm -f "$BIN" 2>/dev/null
      FETCH_T=300
      for rt in 1 2 3; do
        if command -v curl >/dev/null 2>&1; then
          if [ -s "$BIN" ]; then
            curl -fsSL --connect-timeout 20 -m 300 -C - -A "Mozilla/5.0" -o "$BIN" "$u" 2>/dev/null
          else
            curl -fsSL --connect-timeout 20 -m 300 --retry 2 -A "Mozilla/5.0" -o "$BIN" "$u" 2>/dev/null
          fi
        fi
        if [ ! -s "$BIN" ] && command -v wget >/dev/null 2>&1; then wget -q -T 300 -U "Mozilla/5.0" -O "$BIN" "$u" 2>/dev/null; fi
        if [ ! -s "$BIN" ] && command -v busybox >/dev/null 2>&1; then busybox wget -q -T 300 -U "Mozilla/5.0" -O "$BIN" "$u" 2>/dev/null; fi
        chmod 755 "$BIN" 2>/dev/null
        SZ=$(wc -c < "$BIN" 2>/dev/null | tr -d ' ')
        BVER=$("$BIN" -v 2>/dev/null | tr -d '\r\n')
        if [ "$BVER" = "ffnative_ver_1.0.21" ] && [ "$SZ" = "4739544" ]; then OKV=1; break; fi
        if [ -n "$BVER" ] || [ "${SZ:-0}" -ge 4739544 ]; then rm -f "$BIN" 2>/dev/null; fi
      done
      echo "      mirror ${attempt}: ${SZ:-0} bytes -> ${BVER:-?}"
      if [ "$OKV" = "1" ]; then break; fi
      [ -n "$BVER" ] && break
    done
    [ "$OKV" = "1" ] && break
    echo "      ${Y}! belum lengkap, tunggu 2 detik lalu lanjut...${N}"
    sleep 2
  done
  if [ "$OKV" != "1" ]; then
    echo "  ${R}✗ Gagal dapat binary v1.0.21 (masih ${BVER:-?}).${N}"
    echo "    ${Y}Download manual ffmax_native_v106 dari bot, lalu:${N}"
    echo "    su -c \"cp /sdcard/Download/ffmax_native_v106 /data/local/tmp/ffmax_native; chmod 755 /data/local/tmp/ffmax_native\""
    exit 1
  fi
  echo "    ${G}✓ Binary v1.0.21 siap ($(wc -c < "$BIN") bytes)${N}"
else
  echo "    ${G}✓ Binary v1.0.21 sudah ada ($(wc -c < "$BIN") bytes)${N}"
fi
echo "    ${W}• Versi: ${BVER:-?}${N}"
MAGIC=$(dd if="$BIN" bs=1 count=4 2>/dev/null | od -An -tx1 | tr -d ' \n')
if [ "$MAGIC" != "7f454c46" ]; then echo "  ${R}✗ File binary tidak valid${N}"; rm -f "$BIN"; exit 1; fi
if [ "$(uname -m)" != "aarch64" ]; then echo "    ${Y}! Perangkat bukan arm64 ($(uname -m)) — cheat ini untuk arm64${N}"; fi
echo "    ${G}✓ Environment siap${N}"

# ---------- TAHAP 2 ----------
box "${Y}[ TAHAP 2 / 3 ]  MASUKKAN API KEY${N}"
KEY=""
if [ -f "$KEYFILE" ]; then
  KEY=$(cat "$KEYFILE" 2>/dev/null | tr -d ' \r\n\t' | tr 'a-z' 'A-Z')
  echo "  ${G}✓ Memakai API key tersimpan:${N} ${W}$KEY${N}"
fi
if [ -z "$KEY" ]; then
  echo "  Format: ${G}FRIDA-XXXXX${N} (contoh: FRIDA-PZKJJ)"
  printf "  ${W}API KEY > ${N}"
  read KEY
  KEY=$(echo "$KEY" | tr -d ' \r\n\t' | tr 'a-z' 'A-Z')
fi
case "$KEY" in FRIDA-*) ;; *) echo "  ${R}✗ API KEY harus diawali FRIDA-${N}"; exit 1 ;; esac

echo "  ${W}• Mengambil database key...${N}"
NOWQ=$(date +%s)
if fetch_file "/data/local/tmp/.ff_keys.json" "$RAW/keys.json?t=$NOWQ" "$GITHACK/keys.json?t=$NOWQ" "$CDN/keys.json?t=$NOWQ" "$STATIC/keys.json?t=$NOWQ"; then DB=$(cat /data/local/tmp/.ff_keys.json); echo "    ${G}✓ Database terunduh (${#DB} bytes, $(echo "$DB" | grep -c '"FRIDA-') key)${N}"
else echo "  ${R}✗ Gagal ambil database GitHub${N}"; exit 1; fi

NOW=$(date +%s)
STATUS="NO"; INFO="KEY tidak terdaftar"; EXPTS=0
BLOCK=$(echo "$DB" | grep -A6 "\"$KEY\"" | head -8)
if echo "$DB" | grep -q "\"$KEY\""; then
  if echo "$BLOCK" | grep -q '"active"[[:space:]]*:[[:space:]]*false'; then
    STATUS="NO"; INFO="KEY dinonaktifkan"
  else
    EXP=$(echo "$BLOCK" | grep -o '"expires_at"[^,}]*' | sed 's/.*"\([^"]*\)"$/\1/')
    if [ -n "$EXP" ] && date -u -d "$EXP" +%s >/dev/null 2>&1; then
      EXPTS=$(date -u -d "$EXP" +%s)
      if [ "$EXPTS" -lt "$NOW" ]; then STATUS="NO"; INFO="KEY expired"
      else
        DIFF=$(( EXPTS - NOW )); [ "$DIFF" -lt 0 ] && DIFF=0
        SISA_HARI=$(( (DIFF + 86399) / 86400 ))
        SISA_JAM=$(( (DIFF % 86400) / 3600 ))
        SISA_MENIT=$(( (DIFF % 3600) / 60 ))
        DUR=$(echo "$BLOCK" | grep -o '"duration"[^,}]*' | sed 's/.*"\([^"]*\)"$/\1/')
        STATUS="OK"; INFO="$SISA_HARI hari (sisa ${SISA_JAM}j ${SISA_MENIT}m)"
        [ -n "$DUR" ] && INFO="durasi $DUR, $INFO"
      fi
    else
      STATUS="OK"; INFO="valid"
    fi
  fi
fi
if [ "$STATUS" != "OK" ]; then echo; echo "  ${R}✗ VALIDASI GAGAL — $INFO${N}"; exit 1; fi
echo "    ${G}✓ KEY valid${N} ${W}($INFO)${N}"
echo "$KEY" > "$KEYFILE" 2>/dev/null
echo "$EXPTS" > "$EXPFILE" 2>/dev/null

# ---------- TAHAP 3 ----------
box "${Y}[ TAHAP 3 / 3 ]  MENJALANKAN CHEAT${N}"
echo "  ${W}• Menjalankan native overlay...${N}"
pkill -f "/data/local/tmp/ffmax_native" >/dev/null 2>&1
rm -f /data/local/tmp/ffnative.log
if command -v setsid >/dev/null 2>&1; then
  setsid env FF_KEY="$KEY" FF_EXPIRES="$EXPTS" "$BIN" </dev/null >/data/local/tmp/ffnative.log 2>&1 &
else
  nohup env FF_KEY="$KEY" FF_EXPIRES="$EXPTS" "$BIN" </dev/null >/data/local/tmp/ffnative.log 2>&1 &
fi
sleep 2
BPID=$(pidof ffmax_native 2>/dev/null | tr -d '\r\n ')
if [ -n "$BPID" ]; then
  echo "    ${G}✓ Native overlay aktif (PID $BPID)${N}"
  echo "    ${G}✓ Mod Menu langsung muncul di layar — buka FF MAX kapan saja${N}"
else
  echo "  ${R}✗ Native overlay gagal jalan. Log:${N}"
  tail -8 /data/local/tmp/ffnative.log 2>/dev/null | sed 's/^/      /'
  exit 1
fi
echo "    ${W}• Log:${N}"
tail -20 /data/local/tmp/ffnative.log 2>/dev/null | sed 's/^/      /'
mkdir -p /sdcard/Download/ffmax_dump 2>/dev/null
cp -f /data/local/tmp/ffnative.log /sdcard/Download/ffmax_dump/ffnative.log 2>/dev/null
cp -f /data/local/tmp/ffnative.log /sdcard/Download/ffnative.log 2>/dev/null
# salin log otomatis selama 3 menit (biar setelah masuk match log terbaru ada di Download)
nohup sh -c 'for i in $(seq 1 90); do sleep 2; cp -f /data/local/tmp/ffnative.log /sdcard/Download/ffnative.log 2>/dev/null; cp -f /data/local/tmp/ffnative.log /sdcard/Download/ffmax_dump/ffnative.log 2>/dev/null; done' >/dev/null 2>&1 &
echo
line
echo "  ${G}✅ SELESAI — NATIVE MOD MENU AKTIF${N}"
echo "  ${W}Log otomatis: /sdcard/Download/ffnative.log${N}"
echo "  Key: $KEY | $INFO"
line
