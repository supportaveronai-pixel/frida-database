#!/system/bin/sh
# ==========================================
#  FF MAX CHEAT LOADER — 3 TAHAP
#  Support Root / Temp Root (MT Manager)
# ==========================================
KEYS_URL="https://raw.githubusercontent.com/supportaveronai-pixel/frida-database/main/keys.json"
FRIDA_SCRIPT_URL="https://raw.githubusercontent.com/supportaveronai-pixel/frida-database/main/ffmax.js"
PKG="com.dts.freefiremax"
CACHE="/data/local/tmp/.ff_keys.json"

# fetch_file <output> <url1> <url2> ...
fetch_file(){
  out="$1"; shift
  for u in "$@"; do
    if command -v curl >/dev/null 2>&1 && curl -fsSL -m 25 -A "Mozilla/5.0" -o "$out" "$u" 2>/dev/null && [ -s "$out" ]; then return 0; fi
    if command -v wget >/dev/null 2>&1 && wget -q -T 25 -U "Mozilla/5.0" -O "$out" "$u" 2>/dev/null && [ -s "$out" ]; then return 0; fi
    if command -v busybox >/dev/null 2>&1 && busybox wget -q -T 25 -U "Mozilla/5.0" -O "$out" "$u" 2>/dev/null && [ -s "$out" ]; then return 0; fi
  done
  return 1
}
KEYS_URLS="https://cdn.jsdelivr.net/gh/supportaveronai-pixel/frida-database@main/keys.json https://raw.githubusercontent.com/supportaveronai-pixel/frida-database/main/keys.json https://github.com/supportaveronai-pixel/frida-database/raw/main/keys.json"
SCRIPT_URLS="https://cdn.jsdelivr.net/gh/supportaveronai-pixel/frida-database@main/ffmax.js https://raw.githubusercontent.com/supportaveronai-pixel/frida-database/main/ffmax.js https://github.com/supportaveronai-pixel/frida-database/raw/main/ffmax.js"

R="\033[1;31m"; G="\033[1;32m"; Y="\033[1;33m"; C="\033[1;36m"; W="\033[1;37m"; N="\033[0m"
line(){ echo "${C}────────────────────────────────────${N}"; }
box(){ echo; line; echo "  $1"; line; }

# ---------- TAHAP 1 : MENGAKTIFKAN ----------
box "${Y}[ TAHAP 1 / 3 ]  MENGAKTIFKAN...${N}"
echo "  ${W}• Cek akses root${N}"
if [ "$(id -u)" = "0" ]; then echo "    ${G}✓ Root aktif (uid=0)${N}"; ROOT=1
else
  if command -v su >/dev/null 2>&1; then
    su -c "echo ok" >/dev/null 2>&1 && { echo "    ${G}✓ Root via su${N}"; ROOT=1; } || { echo "    ${Y}! Root tidak aktif (lanjut mode biasa)${N}"; ROOT=0; }
  else echo "    ${Y}! su tidak ada (lanjut mode biasa)${N}"; ROOT=0; fi
fi
echo "  ${W}• Cek aplikasi Free Fire MAX${N}"
if pm list packages 2>/dev/null | grep -q "$PKG"; then echo "    ${G}✓ $PKG terpasang${N}"
else echo "    ${Y}! $PKG tidak ditemukan${N}"; fi
echo "  ${W}• Menyiapkan Frida${N}"
FS_TMP="/data/local/tmp/frida-server"
FS_URL="https://github.com/frida/frida/releases/download/17.32.2/frida-server-17.32.2-android-arm64.xz"
if [ ! -x "$FS_TMP" ]; then
  echo "    ${Y}• frida-server belum ada, mengunduh otomatis...${N}"
  DL="/data/local/tmp/frida-server.xz"
  fetch_file "$DL" "$FS_URL"
  if [ -s "$DL" ]; then
    if command -v xz >/dev/null 2>&1; then xz -d -f "$DL" 2>/dev/null; mv -f /data/local/tmp/frida-server /data/local/tmp/frida-server 2>/dev/null; fi
    # fallback: hasil xz -d nama file tanpa .xz
    if [ -f "/data/local/tmp/frida-server" ]; then chmod 755 "$FS_TMP"; echo "    ${G}✓ frida-server terpasang${N}"; else echo "    ${Y}! Gagal extract xz (install xz / extract manual)${N}"; fi
  else
    echo "    ${Y}! Gagal download frida-server (cek internet)${N}"
  fi
else
  echo "    ${G}✓ frida-server sudah ada${N}"
fi
if ! command -v frida >/dev/null 2>&1; then
  echo "    ${Y}! Perintah 'frida' belum ada — install di Termux: pkg install python && pip install frida-tools${N}"
fi
sleep 1
echo "    ${G}✓ Environment siap${N}"
sleep 1

# ---------- TAHAP 2 : INPUT API KEY ----------
box "${Y}[ TAHAP 2 / 3 ]  MASUKKAN API KEY${N}"
echo "  Format: ${G}FRIDA-XXXXXX${N}  (contoh: FRIDA-4RK06)"
printf "  ${W}API KEY > ${N}"
read KEY
KEY=$(echo "$KEY" | tr -d ' \r\n\t' | tr 'a-z' 'A-Z')
CASE_KEY="$KEY"
case "$KEY" in
  FRIDA-*) ;;
  *) echo; echo "  ${R}✗ API KEY salah (harus diawali FRIDA-)${N}"; exit 1 ;;
esac
[ -z "$KEY" ] && { echo "  ${R}✗ API KEY kosong${N}"; exit 1; }

echo "  ${W}• Mengambil database key dari GitHub...${N}"
if fetch_file "$CACHE" $KEYS_URLS; then
  DB=$(cat "$CACHE")
  echo "    ${G}✓ Database terunduh (${#DB} bytes)${N}"
else
  echo "  ${R}✗ Gagal ambil database GitHub (cek internet / coba lagi)${N}"; exit 1
fi

TODAY=$(date +%s)
RESULT=$(echo "$DB" | node -e '
let s="";process.stdin.on("data",d=>s+=d).on("end",()=>{
 try{
  const db=JSON.parse(s), key=process.argv[1], today=parseInt(process.argv[2]);
  const rec=db.keys && db.keys[key];
  if(!rec){console.log("NO|KEY tidak terdaftar");return;}
  if(rec.active===false){console.log("NO|KEY dinonaktifkan");return;}
  const exp=Math.floor(new Date(rec.expires_at).getTime()/1000);
  if(isNaN(exp)||exp<today){console.log("NO|KEY expired / kadaluarsa");return;}
  const sisa=Math.ceil((exp-today)/86400);
  console.log("OK|"+sisa+" hari");
 }catch(e){console.log("NO|DB error: "+e.message);}
})' "$CASE_KEY" "$TODAY" 2>/dev/null)

if [ -z "$RESULT" ]; then
  # fallback tanpa node: grep sederhana
  if echo "$DB" | grep -q "\"$CASE_KEY\""; then RESULT="OK|"; else RESULT="NO|KEY tidak terdaftar"; fi
fi

STATUS=${RESULT%%|*}; INFO=${RESULT#*|}
if [ "$STATUS" != "OK" ]; then
  echo; echo "  ${R}✗ VALIDASI GAGAL — $INFO${N}"; exit 1
fi
echo "    ${G}✓ KEY valid${N} ${W}($INFO)${N}"

# ---------- TAHAP 3 : MENJALANKAN CHEAT ----------
box "${Y}[ TAHAP 3 / 3 ]  MENJALANKAN CHEAT${N}"
echo "  ${W}• Mengambil script Frida terbaru...${N}"
SAVE="/data/local/tmp/ffmax.js"
if fetch_file "$SAVE" $SCRIPT_URLS; then
  echo "    ${G}✓ Script terunduh ($(wc -c < "$SAVE" 2>/dev/null) bytes)${N}"
else
  echo "    ${R}✗ Gagal download script${N}"; exit 1
fi
echo "  ${W}• Menjalankan Free Fire MAX...${N}"
if [ "$ROOT" = "1" ]; then
  su -c "monkey -p $PKG -c android.intent.category.LAUNCHER 1" >/dev/null 2>&1 || su -c "am start -n $PKG/com.dts.freefiremax.MainActivity" >/dev/null 2>&1
  sleep 8
  # auto ambil hasil dump (Zygisk-Il2CppDumper / temp root) ke Download
  DUMPDIR="/sdcard/Download/ffmax_dump"
  mkdir -p "$DUMPDIR" 2>/dev/null
  for f in dump.cs script.json stringliteral.json ff_dump.txt; do
    if su -c "[ -f /data/local/tmp/$f ]" 2>/dev/null; then
      su -c "cp -f /data/local/tmp/$f $DUMPDIR/$f" 2>/dev/null
      su -c "chmod 644 $DUMPDIR/$f" 2>/dev/null
      echo "    ${G}✓ Dump ditemukan: $DUMPDIR/$f${N}"
    fi
  done
  # auto nyalakan frida-server kalau ada (tanpa buka app root)
  for FS in /data/local/tmp/frida-server /data/adb/frida-server; do
    if su -c "[ -x $FS ]" 2>/dev/null; then
      su -c "pkill -f frida-server" >/dev/null 2>&1
      su -c "$FS >/dev/null 2>&1 &" 2>/dev/null
      sleep 2
      echo "    ${G}✓ frida-server otomatis dijalankan${N}"
      break
    fi
  done
  echo "  ${W}• Attach Frida...${N}"
  su -c "frida -U -f $PKG -l $SAVE --no-pause" 2>/dev/null || echo "    ${Y}! Frida server belum jalan — taruh frida-server di /data/local/tmp/${N}"
else
  monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
  sleep 8
  echo "  ${Y}! Tanpa root: jalankan script lewat Frida server manual${N}"
fi
echo
line
echo "  ${G}✅ SELESAI — MOD MENU AKTIF${N}"
echo "  Key: $CASE_KEY | Sisa: $INFO"
line
