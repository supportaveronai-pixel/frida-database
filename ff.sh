#!/system/bin/sh
# FF MAX MOD MENU LOADER — ringan, tanpa gzip/base64, simpan API key
PKG="com.dts.freefiremax"
INJ="/data/local/tmp/frida-inject"
JS="/data/local/tmp/.ffs.js"
KEYFILE="/data/local/tmp/.ff_key"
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
else echo "    ${Y}! Root tidak aktif${N}"; ROOT=0; fi

echo "  ${W}• Cek Free Fire MAX${N}"
if pm list packages 2>/dev/null | grep -q "$PKG"; then echo "    ${G}✓ $PKG terpasang${N}"; else echo "    ${R}✗ $PKG tidak ditemukan${N}"; exit 1; fi

# bersihkan sisa file lama yang makan storage
rm -f /data/local/tmp/frida-server /data/local/tmp/frida-server.xz /data/local/tmp/.ff.gz /data/local/tmp/.fi_all /data/local/tmp/fi_part* /data/local/tmp/.fi16_all /data/local/tmp/fi16_part* 2>/dev/null
CUR_SZ=0
CUR_VER=""
if [ -f "$INJ" ]; then CUR_SZ=$(wc -c "$INJ" 2>/dev/null | awk '{print $1}'); fi
if [ -x "$INJ" ]; then CUR_VER=$("$INJ" --version 2>/dev/null | head -1 | tr -d '\r\n '); fi
if [ ! -x "$INJ" ] || [ "$CUR_SZ" != "85575968" ] || [ "$CUR_VER" != "17.32.2" ]; then
  echo "  ${W}• Menyiapkan frida-inject 17.32.2 (5 part CDN, 85 MB)...${N}"
  rm -f "$INJ" /data/local/tmp/fi_part* /data/local/tmp/.fi_all 2>/dev/null
  FETCH_T=180
  OK=1
  for i in 0 1 2 3 4; do
    if [ "$i" = "4" ]; then EXPECT=17115196; else EXPECT=17115193; fi
    P="/data/local/tmp/fi_part$i"
    GOT=0
    for try in 1 2 3; do
      echo "    ${Y}• Part $i/4 (percobaan $try)...${N}"
      rm -f "$P" 2>/dev/null
      if fetch_file "$P" "$CDN/bin/fi_part$i" "$RAW/bin/fi_part$i" "$GITHACK/bin/fi_part$i"; then
        SZ=$(wc -c "$P" 2>/dev/null | awk '{print $1}')
        echo "      ukuran: ${SZ:-0} bytes (harus $EXPECT)"
        if [ "${SZ:-0}" = "$EXPECT" ]; then GOT=1; break; fi
        echo "      ${Y}! ukuran salah, ulangi...${N}"
      else
        echo "      ${R}✗ download gagal${N}"
      fi
    done
    if [ "$GOT" != "1" ]; then echo "    ${R}✗ Part $i gagal / tidak lengkap${N}"; OK=0; break; fi
  done
  if [ "$OK" = "1" ]; then
    cat /data/local/tmp/fi_part0 /data/local/tmp/fi_part1 /data/local/tmp/fi_part2 /data/local/tmp/fi_part3 /data/local/tmp/fi_part4 > "$INJ"
    rm -f /data/local/tmp/fi_part* 2>/dev/null
    chmod 755 "$INJ"
  fi
  ALL_SZ=$(wc -c "$INJ" 2>/dev/null | awk '{print $1}')
  echo "    ${W}• Total: ${ALL_SZ:-0} bytes (harus 85575968)${N}"
  if [ "${ALL_SZ:-0}" != "85575968" ]; then
    echo "    ${Y}! Total tidak lengkap — cek storage HP${N}"
    rm -f "$INJ"
  fi
  FETCH_T=90
  if [ -x "$INJ" ] && [ "$(wc -c < "$INJ" 2>/dev/null | tr -d ' ')" = "85575968" ]; then
    chmod 755 "$INJ"
    VER=$($INJ --version 2>/dev/null | head -1 | tr -d '\r\n ')
    if [ "$VER" = "17.32.2" ]; then
      echo "    ${G}✓ frida-inject siap (85575968 bytes) versi: 17.32.2${N}"
    else
      echo "    ${Y}! versi tidak valid (${VER:-?}) — file dihapus${N}"; rm -f "$INJ"
    fi
  else
    echo "    ${Y}! Gagal siapkan frida-inject${N}"; rm -f "$INJ"
  fi
else
  echo "    ${G}✓ frida-inject sudah ada ($(wc -c < "$INJ") bytes)${N}"
fi
echo "    ${G}✓ Environment siap${N}"

# ---------- TAHAP 2 ----------
box "${Y}[ TAHAP 2 / 3 ]  MASUKKAN API KEY${N}"
KEY=""
if [ -f "$KEYFILE" ]; then
  KEY=$(cat "$KEYFILE" 2>/dev/null | tr -d ' \r\n\t' | tr 'a-z' 'A-Z')
  echo "  ${G}✓ Memakai API key tersimpan:${N} ${W}$KEY${N}"
fi
if [ -z "$KEY" ]; then
  echo "  Format: ${G}FRIDA-XXXXXX${N} (contoh: FRIDA-4RK06)"
  printf "  ${W}API KEY > ${N}"
  read KEY
  KEY=$(echo "$KEY" | tr -d ' \r\n\t' | tr 'a-z' 'A-Z')
fi
case "$KEY" in FRIDA-*) ;; *) echo "  ${R}✗ API KEY harus diawali FRIDA-${N}"; exit 1 ;; esac

echo "  ${W}• Mengambil database key...${N}"
NOWQ=$(date +%s)
if fetch_file "/data/local/tmp/.ff_keys.json" "$RAW/keys.json?t=$NOWQ" "$GITHACK/keys.json?t=$NOWQ" "$CDN/keys.json?t=$NOWQ" "$STATIC/keys.json?t=$NOWQ"; then DB=$(cat /data/local/tmp/.ff_keys.json); echo "    ${G}✓ Database terunduh (${#DB} bytes, $(echo "$DB" | grep -c '"FRIDA-') key)${N}"
else echo "  ${R}✗ Gagal ambil database GitHub${N}"; exit 1; fi

TODAY=$(date +%s)
STATUS="NO"; INFO="KEY tidak terdaftar"
BLOCK=$(echo "$DB" | grep -A6 "\"$KEY\"" | head -8)
if echo "$DB" | grep -q "\"$KEY\""; then
  if echo "$BLOCK" | grep -q '"active"[[:space:]]*:[[:space:]]*false'; then
    STATUS="NO"; INFO="KEY dinonaktifkan"
  else
    EXP=$(echo "$BLOCK" | grep -o '"expires_at"[^,}]*' | sed 's/.*"\([^"]*\)"$/\1/')
    if [ -n "$EXP" ] && date -u -d "$EXP" +%s >/dev/null 2>&1; then
      EXPTS=$(date -u -d "$EXP" +%s)
      if [ "$EXPTS" -lt "$TODAY" ]; then STATUS="NO"; INFO="KEY expired"
      else
        DIFF=$(( EXPTS - TODAY )); [ "$DIFF" -lt 0 ] && DIFF=0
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

# ---------- TAHAP 3 ----------
box "${Y}[ TAHAP 3 / 3 ]  MENJALANKAN CHEAT${N}"
echo "  ${W}• Mengambil script mod menu...${N}"
if fetch_file "$JS" "$RAW/ffmax.js" "$GITHACK/ffmax.js" "$CDN/ffmax.js"; then echo "    ${G}✓ Script terunduh ($(wc -c < "$JS") bytes)${N}"
else echo "  ${R}✗ Gagal download script${N}"; exit 1; fi

echo "  ${W}• Menunggu Free Fire MAX dibuka (oleh kamu)...${N}"
[ "$ROOT" = "1" ] && su -c "appops set $PKG SYSTEM_ALERT_WINDOW allow" >/dev/null 2>&1
PID=""
for i in $(seq 1 150); do
  sleep 2
  if [ "$ROOT" = "1" ]; then PID=$(su -c "pidof $PKG" 2>/dev/null | tr -d '\r\n '); else PID=$(pidof $PKG 2>/dev/null | tr -d '\r\n '); fi
  if [ -n "$PID" ]; then
    echo "    ${G}✓ Free Fire MAX terdeteksi (PID $PID)${N}"
    break
  fi
done
printf "      menunggu"
if [ -n "$PID" ] && [ -x "$INJ" ]; then
  echo ""
  sleep 5
  rm -f /data/local/tmp/ff_menu.log /data/local/tmp/frida_inject.log
  if [ "$ROOT" = "1" ]; then nohup su -c "$INJ -p $PID -s $JS" >/data/local/tmp/frida_inject.log 2>&1 & else nohup "$INJ" -p "$PID" -s "$JS" >/data/local/tmp/frida_inject.log 2>&1 & fi
  sleep 10
  echo "    ${W}• Log inject:${N}"
  if [ -s /data/local/tmp/frida_inject.log ]; then tail -10 /data/local/tmp/frida_inject.log | sed 's/^/      /'; else echo "      (kosong)"; fi
  echo "    ${G}✓ Mod menu muncul di dalam game.${N}"
  mkdir -p /sdcard/Download/ffmax_dump 2>/dev/null
  cp -f /data/local/tmp/frida_inject.log /sdcard/Download/ffmax_dump/frida_inject.log 2>/dev/null
else
  echo ""
  echo "    ${Y}! Free Fire MAX tidak dibuka dalam 5 menit / frida-inject tidak ada${N}"
fi
echo
line
echo "  ${G}✅ SELESAI — MOD MENU AKTIF${N}"
echo "  Key: $KEY | Sisa: $INFO"
line
