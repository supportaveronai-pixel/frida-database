// FF MAX 2.135.1 arm64 — Frida overlay Mod Menu
// Menu muncul di atas game, ada tombol X untuk close & tombol "MOD" untuk buka lagi.

Java.perform(function () {
  var cfg = {
    aim_enable: false, aim_silent: false, aim_collider: false, aim_line: false,
    aim_visible: true, aim_bone: "head", aim_fov: 300, aim_smooth: 0,
    esp_enable: true, esp_box: true, esp_line: false, esp_name: false,
    esp_hp: false, esp_dist: true, esp_skeleton: false, ignore_knocked: false,
    misc_speed: false, speed_multiplier: 4.80, cheat_active: false
  };

  var ActivityThread = Java.use("android.app.ActivityThread");
  var app = ActivityThread.currentApplication();
  if (!app) { console.log("[FF] no application"); return; }
  var ctx = app.getApplicationContext();
  var win = ctx.getSystemService("window");
  var Handler = Java.use("android.os.Handler");
  var Looper = Java.use("android.os.Looper");
  var handler = Handler.$new(Looper.getMainLooper());
  var LayoutParams = Java.use("android.view.WindowManager$LayoutParams");
  var PixelFormat = Java.use("android.graphics.PixelFormat");
  var Gravity = Java.use("android.view.Gravity");
  var Build = Java.use("android.os.Build$VERSION");
  var LinearLayout = Java.use("android.widget.LinearLayout");
  var TextView = Java.use("android.widget.TextView");
  var Button = Java.use("android.widget.Button");
  var CheckBox = Java.use("android.widget.CheckBox");
  var ScrollView = Java.use("android.widget.ScrollView");
  var View = Java.use("android.view.View");
  var OnClickListener = Java.use("android.view.View$OnClickListener");
  var TYPE = Build.SDK_INT.value >= 26 ? 2038 : 2002;

  var menuView = null;
  var fab = null;
  var listViews = [];

  function dp(v) { return Math.round(v * ctx.getResources().getDisplayMetrics().density.value); }

  function addLabel(parent, text, size, color) {
    var tv = TextView.$new(ctx);
    tv.setText(text);
    tv.setTextSize(size);
    tv.setTextColor(color);
    tv.setPadding(dp(8), dp(4), dp(8), dp(4));
    parent.addView(tv);
    return tv;
  }

  function addCheck(parent, label, key, onChange) {
    var cb = CheckBox.$new(ctx);
    cb.setText(label);
    cb.setTextColor(-1);
    cb.setTextSize(14);
    cb.setChecked(!!cfg[key]);
    cb.setPadding(dp(8), dp(2), dp(8), dp(2));
    cb.setOnCheckedChangeListener(null);
    // gunakan OnClickListener via registerClass sekali
    var l = Listener.$new(function (v) { }, null);
    cb.setTag(key);
    cb.setOnClickListener(checkListener);
    parent.addView(cb);
    listViews.push(cb);
    return cb;
  }

  var CheckListener = Java.registerClass({
    name: "com.ff.modmenu.CheckListener",
    implements: [OnClickListener],
    methods: {
      onClick: function (v) {
        try {
          var k = v.getTag().toString();
          var cb = Java.cast(v, CheckBox);
          for (var i = 0; i < listViews.length; i++) {
            if (listViews[i].getTag().toString() === k) {
              cfg[k] = cb.isChecked();
              if (k === "cheat_active") console.log("[FF] cheat_active=" + cfg.cheat_active);
              else console.log("[FF] " + k + "=" + cfg[k]);
            }
          }
        } catch (e) {}
      }
    }
  });
  var checkListener = CheckListener.$new();
  var Listener = CheckListener;

  function makeParams(w, h, x, y) {
    var p = LayoutParams.$new(w, h, TYPE,
      LayoutParams.FLAG_NOT_FOCUSABLE.value | LayoutParams.FLAG_NOT_TOUCH_MODAL.value,
      PixelFormat.TRANSLUCENT.value);
    p.gravity = Gravity.TOP.value | Gravity.START.value;
    p.x = x; p.y = y;
    return p;
  }

  function buildMenu() {
    var root = LinearLayout.$new(ctx);
    root.setOrientation(1);
    root.setBackgroundColor(-15068148); // dark
    root.setPadding(dp(6), dp(6), dp(6), dp(6));

    var header = LinearLayout.$new(ctx);
    header.setOrientation(0);
    var title = TextView.$new(ctx);
    title.setText("FF MOD MENU v1.2");
    title.setTextColor(-15510016); // purple-ish
    title.setTextSize(16);
    title.setPadding(dp(8), dp(6), dp(8), dp(6));
    header.addView(title, LinearLayout.LayoutParams.$new(0, -2, 1));

    var closeBtn = Button.$new(ctx);
    closeBtn.setText("X");
    closeBtn.setTextColor(-65536);
    closeBtn.setTextSize(16);
    closeBtn.setOnClickListener(CloseListener.$new());
    header.addView(closeBtn, LinearLayout.LayoutParams.$new(dp(48), dp(42)));
    root.addView(header);

    var scroll = ScrollView.$new(ctx);
    var body = LinearLayout.$new(ctx);
    body.setOrientation(1);

    addLabel(body, "AIMBOT", 12, -8355712);
    addCheck(body, "Aimbot", "aim_enable");
    addCheck(body, "Aim Collider", "aim_collider");
    addCheck(body, "Silent Aim", "aim_silent");
    addCheck(body, "Aim Line", "aim_line");
    addCheck(body, "Visible Check", "aim_visible");

    addLabel(body, "VISUALS / ESP", 12, -8355712);
    addCheck(body, "ESP Enable", "esp_enable");
    addCheck(body, "ESP Box", "esp_box");
    addCheck(body, "ESP Line", "esp_line");
    addCheck(body, "ESP Name", "esp_name");
    addCheck(body, "ESP Health", "esp_hp");
    addCheck(body, "ESP Distance", "esp_dist");
    addCheck(body, "ESP Skeleton", "esp_skeleton");
    addCheck(body, "Ignore Knocked", "ignore_knocked");

    addLabel(body, "MISC", 12, -8355712);
    addCheck(body, "Speed Hack (4.80x)", "misc_speed");

    addLabel(body, "CHEAT CONTROL", 12, -8355712);
    addCheck(body, "Aktifkan Cheat", "cheat_active");

    scroll.addView(body);
    root.addView(scroll, LinearLayout.LayoutParams.$new(-1, dp(430)));
    return root;
  }

  var CloseListener = Java.registerClass({
    name: "com.ff.modmenu.CloseListener",
    implements: [OnClickListener],
    methods: {
      onClick: function (v) {
        handler.post(Java.registerClass({
          name: "com.ff.modmenu.HideRunnable",
          implements: [Java.use("java.lang.Runnable")],
          methods: { run: function () { hideMenu(); } }
        }).$new());
      }
    }
  });

  var OpenListener = Java.registerClass({
    name: "com.ff.modmenu.OpenListener",
    implements: [OnClickListener],
    methods: {
      onClick: function (v) {
        handler.post(Java.registerClass({
          name: "com.ff.modmenu.ShowRunnable",
          implements: [Java.use("java.lang.Runnable")],
          methods: { run: function () { showMenu(); } }
        }).$new());
      }
    }
  });

  function hideMenu() {
    try {
      if (menuView) { win.removeView(menuView); menuView = null; }
      if (!fab) {
        fab = Button.$new(ctx);
        fab.setText("MOD");
        fab.setTextColor(-1);
        fab.setBackgroundColor(-11576321);
        fab.setTextSize(14);
        fab.setOnClickListener(OpenListener.$new());
        win.addView(fab, makeParams(dp(64), dp(44), dp(16), dp(120)));
      }
    } catch (e) { console.log("[FF] hide err " + e); }
  }

  function showMenu() {
    try {
      if (fab) { win.removeView(fab); fab = null; }
      if (menuView) { win.removeView(menuView); menuView = null; }
      listViews = [];
      menuView = buildMenu();
      var w = dp(260), h = dp(540);
      win.addView(menuView, makeParams(w, h, dp(24), dp(100)));
      console.log("[FF] menu shown");
    } catch (e) { console.log("[FF] show err " + e); }
  }

  // jalankan di main thread
  showMenu();
  console.log("[FF] overlay menu initialized; cheat_active=" + cfg.cheat_active);
});
