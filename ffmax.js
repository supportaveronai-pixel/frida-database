// FF MAX — Frida overlay Mod Menu (light theme, red accent, tabs)
function _log(msg) {
  try {
    var f = new File("/data/local/tmp/ff_menu.log", "a");
    f.write("[FF] " + msg + "\n"); f.flush(); f.close();
  } catch (e) {}
}

Java.perform(function () {
  _log("script start");
  var ActivityThread = Java.use("android.app.ActivityThread");
  var app = ActivityThread.currentApplication();
  if (!app) { _log("no application"); return; }
  var ctx = app.getApplicationContext();
  var win = ctx.getSystemService("window");
  var Handler = Java.use("android.os.Handler");
  var Looper = Java.use("android.os.Looper");
  var handler = Handler.$new(Looper.getMainLooper());
  var LayoutParams = Java.use("android.view.WindowManager$LayoutParams");
  var PixelFormat = Java.use("android.graphics.PixelFormat");
  var Gravity = Java.use("android.view.Gravity");
  var Build = Java.use("android.os.Build$VERSION");
  var WebView = Java.use("android.webkit.WebView");
  var Button = Java.use("android.widget.Button");
  var OnClickListener = Java.use("android.view.View$OnClickListener");
  var Runnable = Java.use("java.lang.Runnable");
  var TYPE = Build.SDK_INT.value >= 26 ? 2038 : 2002;
  var dp = function (v) { return Math.round(v * ctx.getResources().getDisplayMetrics().density.value); };

  function tog(k,t,s,on){return '<div class="item"><div><b>'+t+'</b><small>'+s+'</small></div><div class="sw'+(on?' on':'')+'" onclick="toggle(this,\''+k+'\')"><i></i></div></div>';}
  function row(t,c){return '<div class="item"><div><b>'+t+'</b></div>'+c+'</div>';}
  function slider(k,t,s,mn,mx,st,v,u){return '<div class="row2"><div style="display:flex;justify-content:space-between"><b>'+t+'</b><span class="val" id="v_'+k+'">'+v+u+'</span></div><small style="color:#9ca3af;font-size:9px">'+s+'</small><input type="range" min="'+mn+'" max="'+mx+'" step="'+st+'" value="'+v+'" oninput="set(\''+k+'\',this.value);document.getElementById(\'v_'+k+'\').textContent=this.value+\''+u+'\'"></div>';}

  var html = `<!DOCTYPE html><html><head><meta name="viewport" content="width=device-width,initial-scale=1">
<style>
*{box-sizing:border-box;-webkit-tap-highlight-color:transparent;font-family:Arial,sans-serif}
body{margin:0;background:#f4f5f7;color:#1a1a1a;font-size:13px;user-select:none}
.top{display:flex;align-items:center;background:#fff;border-bottom:2px solid #e11d48;padding:6px 8px}
.top b{color:#e11d48;font-size:15px;flex:1}
.x{background:#e11d48;color:#fff;border:none;border-radius:4px;width:26px;height:24px;font-weight:700;font-size:14px}
.tabs{display:flex;background:#fff;border-bottom:1px solid #e5e7eb}
.tab{flex:1;text-align:center;padding:7px 2px;font-size:11px;font-weight:700;color:#6b7280;border-bottom:2px solid transparent}
.tab.on{color:#e11d48;border-bottom-color:#e11d48}
.page{display:none;padding:6px 8px 14px}.page.on{display:block}
.sect{font-size:10px;font-weight:700;color:#9ca3af;margin:8px 0 4px;letter-spacing:.5px}
.item{display:flex;align-items:center;justify-content:space-between;background:#fff;border:1px solid #e5e7eb;border-radius:8px;padding:8px 10px;margin-bottom:5px}
.item small{display:block;color:#9ca3af;font-size:9px}
.sw{width:36px;height:20px;border-radius:20px;background:#d1d5db;position:relative;transition:.15s;flex:none}
.sw.on{background:#e11d48}.sw i{position:absolute;top:2px;left:2px;width:16px;height:16px;border-radius:50%;background:#fff;transition:.15s}
.sw.on i{left:18px}
.val{color:#e11d48;font-weight:700;font-size:11px}
input[type=range]{width:100%;accent-color:#e11d48}
select{background:#fff;border:1px solid #d1d5db;border-radius:6px;padding:4px;font-size:11px}
.row2{background:#fff;border:1px solid #e5e7eb;border-radius:8px;padding:7px 10px;margin-bottom:5px}
</style></head><body>
<div class="top"><b>Mod Menu</b><button class="x" onclick="closeMenu()">X</button></div>
<div class="tabs">
 <div class="tab on" data-p="aim">AimBot</div><div class="tab" data-p="vis">Visuals</div>
 <div class="tab" data-p="misc">Misc</div><div class="tab" data-p="set">Setting</div>
</div>
<div class="page on" id="p-aim">
 <div class="sect">AIMBOT</div>
 ${tog("aim_enable","Aimbot","Aktifkan aimbot",true)}
 ${tog("aim_visible","Visible Check","Cek musuh terlihat",true)}
 ${tog("aim_silent","Silent Aim","Peluru tetap kena",false)}
 ${tog("aim_collider","Aim Collider","Collider aim",false)}
 ${tog("aim_line","Aim Line","Garis ke target",false)}
 ${slider("aim_fov","Aim FOV","Default 300px",50,700,10,300,"px")}
 ${row("Bone Target", "<select id='aim_bone' onchange=\"set('aim_bone',this.value)\"><option value='head'>Head</option><option value='neck'>Neck</option><option value='body'>Body</option></select>")}
 ${slider("aim_speed","Aim Speed","0 = instant",0,100,1,50,"")}
 ${slider("aim_smooth","Aim Smooth","0 = off",0,100,0.5,0,"")}
</div>
<div class="page" id="p-vis">
 <div class="sect">BASIC ESP</div>
 ${tog("esp_enable","ESP","Aktifkan ESP",true)}
 ${tog("esp_box","Box ESP","Kotak musuh",true)}
 ${tog("esp_line","Line ESP","Garis ke musuh",false)}
 ${tog("esp_hp","Health Bar","Bar HP",false)}
 ${tog("esp_name","Name ESP","Nama musuh",false)}
 ${tog("esp_dist","Distance ESP","Jarak",true)}
 ${tog("esp_skeleton","Skeleton ESP","Kerangka",false)}
 ${tog("esp_weapon","Weapon ESP","Senjata",false)}
 ${tog("esp_glow","Glow ESP","Efek glow",false)}
 ${tog("esp_ignore","Ignore Knocked","Abaikan knocked",false)}
 <div class="sect">STYLE</div>
 ${row("Box Style","<select id='esp_box_style' onchange=\"set('esp_box_style',this.value)\"><option value='flat'>Flat</option><option value='corner'>Corner</option><option value='3d'>3D</option></select>")}
 ${row("Line Style","<select id='esp_line_style' onchange=\"set('esp_line_style',this.value)\"><option value='solid'>Solid</option><option value='dashed'>Dashed</option></select>")}
 ${slider("esp_box_thick","Box Thickness","Default 2.0x",1,6,0.5,2,"x")}
 ${slider("esp_text_size","ESP Text Size","Default 15pt",8,30,1,15,"pt")}
</div>
<div class="page" id="p-misc">
 <div class="sect">MISC</div>
 ${tog("misc_speed","Speed Hack","Aktifkan speed hack",false)}
 ${slider("misc_speed_val","Speed Multiplier","Default 4.80x",1,10,0.05,4.8,"x")}
 ${tog("misc_norecoil","No Recoil","Tanpa recoil",false)}
 ${tog("misc_ammo","Unlimited Ammo","Ammo tak terbatas",false)}
 ${tog("misc_fastfire","Fast Fire","Tembak cepat",false)}
 ${tog("misc_damage","High Damage","Damage tinggi",false)}
 ${tog("misc_nospread","No Spread","Tanpa spread",false)}
 ${tog("misc_nospread2","Antenna Hack","Radar musuh",false)}
 ${tog("misc_overlay_bone","Overlay Bone Target","Tampilkan target bone",false)}
</div>
<div class="page" id="p-set">
 <div class="sect">CHEAT CONTROL</div>
 ${tog("cheat_active","Aktifkan Cheat","Default mati",false)}
 <div class="sect">MENU</div>
 ${row("Ukuran Menu","<select id='menu_size' onchange=\"set('menu_size',this.value)\"><option value='260'>Kecil</option><option value='340' selected>Sedang</option><option value='420'>Besar</option></select>")}
 ${row("Bahasa","<select id='lang' onchange=\"set('lang',this.value)\"><option value='id'>Indonesia</option><option value='en'>English</option></select>")}
 <div class="sect">ABOUT</div>
 <div class="row2">License: <b style="color:#e11d48">FRIDA</b><br>Seller: Leoric Valerian<br>Mod Version: v1.2<br>Game: Free Fire MAX<br>Support: @leoricvalerian</div>
</div>
<script>
function tog(k,t,s,on){return '<div class="item"><div><b>'+t+'</b><small>'+s+'</small></div><div class="sw'+(on?' on':'')+'" onclick="toggle(this,\\''+k+'\\')"><i></i></div></div>';}
function row(t,c){return '<div class="item"><div><b>'+t+'</b></div>'+c+'</div>';}
function slider(k,t,s,mn,mx,st,v,u){return '<div class="row2"><div style="display:flex;justify-content:space-between"><b>'+t+'</b><span class="val" id="v_'+k+'">'+v+u+'</span></div><small style="color:#9ca3af;font-size:9px">'+s+'</small><input type="range" min="'+mn+'" max="'+mx+'" step="'+st+'" value="'+v+'" oninput="set(\\''+k+'\\',this.value);document.getElementById(\\'v_'+k+'\\').textContent=this.value+\\''+u+'\\'"></div>';}
const C={};
function toggle(el,k){el.classList.toggle('on');C[k]=el.classList.contains('on');console.log('[FF] '+k+'='+C[k]);}
function set(k,v){C[k]=v;console.log('[FF] '+k+'='+v);}
function closeMenu(){ console.log('[FF] close'); }
document.querySelectorAll('.tab').forEach(t=>t.onclick=()=>{document.querySelectorAll('.tab').forEach(x=>x.classList.remove('on'));document.querySelectorAll('.page').forEach(x=>x.classList.remove('on'));t.classList.add('on');document.getElementById('p-'+t.dataset.p).classList.add('on');});
</script></body></html>`;

  // expose closeMenu to native -> reload with close handler is hard; use JS interface via addJavascriptInterface not available simply.
  html = html.replace("function closeMenu(){ console.log('[FF] close'); }", "function closeMenu(){ closeRequest(); }");

  var menuView = null, fab = null;

  var CloseListener = Java.registerClass({
    name: "com.ff.modmenu.CloseListener", implements: [OnClickListener],
    methods: { onClick: function (v) { hideMenu(); } }
  });
  var OpenListener = Java.registerClass({
    name: "com.ff.modmenu.OpenListener", implements: [OnClickListener],
    methods: { onClick: function (v) { showMenu(); } }
  });
  var JsBridge = Java.registerClass({
    name: "com.ff.modmenu.JsBridge",
    methods: { closeRequest: function () { handler.post(CloseRunnable.$new()); } }
  });
  var CloseRunnable = Java.registerClass({
    name: "com.ff.modmenu.CloseRunnable", implements: [Runnable],
    methods: { run: function () { hideMenu(); } }
  });

  function makeParams(w, h, x, y) {
    var p = LayoutParams.$new(w, h, TYPE,
      LayoutParams.FLAG_NOT_FOCUSABLE.value | LayoutParams.FLAG_NOT_TOUCH_MODAL.value,
      PixelFormat.TRANSLUCENT.value);
    p.gravity = Gravity.TOP.value | Gravity.START.value; p.x = x; p.y = y; return p;
  }

  function hideMenu() {
    handler.post(Java.registerClass({
      name: "com.ff.modmenu.HideRunnable", implements: [Runnable],
      methods: { run: function () {
        try {
          if (menuView) { win.removeView(menuView); menuView = null; }
          if (!fab) {
            fab = Button.$new(ctx); fab.setText("MOD"); fab.setTextColor(-1);
            fab.setBackgroundColor(-2023656); fab.setTextSize(14);
            fab.setOnClickListener(OpenListener.$new());
            win.addView(fab, makeParams(dp(64), dp(44), dp(16), dp(120)));
          }
          _log("menu hidden");
        } catch (e) { _log("hide err " + e); }
      }}
    }).$new());
  }

  function showMenu() {
    handler.post(Java.registerClass({
      name: "com.ff.modmenu.ShowRunnable", implements: [Runnable],
      methods: { run: function () {
        try {
          if (fab) { win.removeView(fab); fab = null; }
          if (menuView) { win.removeView(menuView); menuView = null; }
          var wv = WebView.$new(ctx);
          wv.getSettings().setJavaScriptEnabled(true);
          wv.addJavascriptInterface(JsBridge.$new(), "AndroidFF");
          html = html.replace("closeMenu(){ closeRequest(); }", "closeMenu(){ AndroidFF.closeRequest(); }");
          wv.setBackgroundColor(-1);
          wv.loadDataWithBaseURL(null, html, "text/html", "UTF-8", null);
          menuView = wv;
          win.addView(menuView, makeParams(dp(300), dp(470), dp(24), dp(90)));
          _log("menu shown");
        } catch (e) { _log("show err " + e); }
      }}
    }).$new());
  }

  showMenu();
  _log("overlay initialized");
});
