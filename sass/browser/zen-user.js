// Added 2026-11-07: reduce disk I/O on the slow USB HDD boot disk.
// Keep the browser cache in RAM instead of writing it to the external drive.
user_pref("browser.cache.disk.enable", false);
user_pref("browser.cache.disk.capacity", 0);
user_pref("browser.cache.disk.smart_size.enabled", false);
user_pref("browser.cache.memory.enable", true);
user_pref("browser.cache.memory.capacity", -1);
// Write session state less often (default is every 15s).
user_pref("browser.sessionstore.interval", 60000);

// Hardware video decode (Ivy Bridge / HD 4000) — needs libva-intel-driver.
user_pref("media.ffmpeg.vaapi.enabled", true);
user_pref("media.ffmpeg.vaapi.force-enabled", true);
user_pref("media.hardware-video-decoding.enabled", true);
user_pref("gfx.webrender.all", true);
user_pref("widget.dmabuf.force-enabled", true);
