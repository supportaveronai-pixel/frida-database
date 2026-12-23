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

if [ ! -x "$INJ" ] || [ $(wc -c < "$INJ" 2>/dev/null) -lt 50000000 ]; then
  echo "  ${W}• Menyiapkan frida-inject (5 part CDN)...${N}"
  rm -f /data/local/tmp/fi_part* /data/local/tmp/.fi_all 2>/dev/null
  : > /data/local/tmp/.fi_all
  FETCH_T=180
  OK=1
  for i in 0 1 2 3 4; do
    echo "    ${Y}• Part $i/4...${N}"
    P="/data/local/tmp/fi_part$i"
    rm -f "$P" 2>/dev/null
    if fetch_file "$P" "$CDN/bin/fi_part$i" "$RAW/bin/fi_part$i" "$GITHACK/bin/fi_part$i"; then
      SZ=$(wc -c < "$P" 2>/dev/null | tr -d ' ')
      echo "      ${G}✓ $SZ bytes${N}"
      cat "$P" >> /data/local/tmp/.fi_all
      rm -f "$P" 2>/dev/null
    else
      echo "      ${R}✗ part $i gagal${N}"; OK=0; break
    fi
  done
  if [ "$OK" = "1" ] && [ $(wc -c < /data/local/tmp/.fi_all 2>/dev/null) -gt 50000000 ]; then
    mv -f /data/local/tmp/.fi_all "$INJ"
    chmod 755 "$INJ"
  fi
  FETCH_T=90
  if [ -x "$INJ" ] && [ $(wc -c < "$INJ" 2>/dev/null) -gt 50000000 ]; then
    echo "    ${G}✓ frida-inject siap ($(wc -c < "$INJ") bytes)${N}"
  else
    echo "    ${Y}! Part CDN gagal, coba cepat langsung...${N}"
    if fetch_file "$INJ" "https://files.catbox.moe/esy1qh" "https://github.com/supportaveronai-pixel/frida-database/releases/download/bins-17.32.2/frida-inject"; then chmod 755 "$INJ"; echo "    ${G}✓ frida-inject siap${N}"; else echo "    ${R}✗ Gagal siapkan frida-inject${N}"; fi
  fi
else
  echo "    ${G}✓ frida-inject sudah ada${N}"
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
if fetch_file "/data/local/tmp/.ff_keys.json" "$CDN/keys.json" "$RAW/keys.json" "$STATIC/keys.json" "$GITHACK/keys.json"; then DB=$(cat /data/local/tmp/.ff_keys.json); echo "    ${G}✓ Database terunduh (${#DB} bytes)${N}"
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

echo "  ${W}• Menyiapkan izin overlay & membuka Free Fire MAX...${N}"
if [ "$ROOT" = "1" ]; then
  su -c "appops set $PKG SYSTEM_ALERT_WINDOW allow" >/dev/null 2>&1
  (su -c "monkey -p $PKG -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1" >/dev/null 2>&1 &) 
  sleep 2
  if [ -z "$(su -c "pidof $PKG" 2>/dev/null)" ]; then su -c "am start -a android.intent.action.MAIN -c android.intent.category.LAUNCHER -p $PKG" >/dev/null 2>&1; fi
else
  monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1 &
fi
PID=""
for i in $(seq 1 40); do
  sleep 2
  if [ "$ROOT" = "1" ]; then PID=$(su -c "pidof $PKG" 2>/dev/null | tr -d '\r\n '); else PID=$(pidof $PKG 2>/dev/null | tr -d '\r\n '); fi
  if [ -n "$PID" ]; then echo "    ${G}✓ Game terbuka (PID $PID) — tunggu loading 20s lalu inject menu${N}"; break; fi
done
if [ -n "$PID" ] && [ -x "$INJ" ]; then
  echo "    ${G}✓ Game terdeteksi, tunggu 20 detik biar loading selesai sebelum inject...${N}"
  sleep 20
  echo "    ${G}✓ Inject ke PID $PID (frida-inject)${N}"
  rm -f /data/local/tmp/ff_menu.log /data/local/tmp/frida_inject.log
  if [ "$ROOT" = "1" ]; then su -c "$INJ -p $PID -s $JS >/data/local/tmp/frida_inject.log 2>&1 &" >/dev/null 2>&1; else "$INJ" -p "$PID" -s "$JS" >/data/local/tmp/frida_inject.log 2>&1 & fi
  sleep 12
  echo "    ${W}• Log inject:${N}"
  if [ -s /data/local/tmp/frida_inject.log ]; then tail -8 /data/local/tmp/frida_inject.log | sed 's/^/      /'; else echo "      (kosong)"; fi
  echo "    ${W}• Log menu:${N}"
  if [ -s /data/local/tmp/ff_menu.log ]; then tail -8 /data/local/tmp/ff_menu.log | sed 's/^/      /'; else echo "      (kosong — script frida belum jalan)"; fi
  mkdir -p /sdcard/Download/ffmax_dump 2>/dev/null
  cp -f /data/local/tmp/ff_menu.log /sdcard/Download/ffmax_dump/ff_menu.log 2>/dev/null
  cp -f /data/local/tmp/frida_inject.log /sdcard/Download/ffmax_dump/frida_inject.log 2>/dev/null
  # auto copy dump kalau ada
  DUMPDIR="/sdcard/Download/ffmax_dump"; mkdir -p "$DUMPDIR" 2>/dev/null
  for f in dump.cs script.json stringliteral.json ff_dump.txt ff_menu.log frida_inject.log; do
    if su -c "[ -f /data/local/tmp/$f ]" 2>/dev/null; then su -c "cp -f /data/local/tmp/$f $DUMPDIR/$f; chmod 644 $DUMPDIR/$f" 2>/dev/null; echo "    ${G}✓ Dump: $DUMPDIR/$f${N}"; fi
  done
else
  echo "    ${Y}! Game belum terdeteksi / frida-inject tidak ada${N}"
fi
echo
line
echo "  ${G}✅ SELESAI — MOD MENU AKTIF${N}"
echo "  Key: $KEY | Sisa: $INFO"
line
