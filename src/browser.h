#pragma once

#include <string>

// يمكن تعريف GEMINI_URL في config.h قبل تضمين هذا الملف
#ifndef GEMINI_URL
#define GEMINI_URL "https://gemini.google.com"
#endif

#ifndef GOOGLE_AUTH_URL
#define GOOGLE_AUTH_URL "https://accounts.google.com"
#endif

namespace gemini_pkg {

struct UiHandles {
    void* window     = nullptr;
    void* webview    = nullptr;
    void* header_bar = nullptr;
    void* toolbar    = nullptr;
    void* sidebar    = nullptr;
    void* tab_bar    = nullptr;
    void* status_bar = nullptr;
};

struct BrowserConfig {
    const char* start_url        = GEMINI_URL;
    const char* auth_url         = GOOGLE_AUTH_URL;
    bool allow_google_auth       = true;
    bool block_popups            = true;
    bool hide_all_chrome         = true;
    bool disable_context_menu    = true;
};

inline bool starts_with(const char* value, const char* prefix) {
    if (!value || !prefix) return false;
    std::string v(value);
    std::string p(prefix);
    return v.rfind(p, 0) == 0;
}

// يتحقق هل الرابط مسموح به (Gemini فقط + تسجيل الدخول إذا فُعّل)
inline bool is_uri_allowed(const char* uri, const BrowserConfig& cfg) {
    if (!uri || *uri == '\0') return false;
    if (starts_with(uri, cfg.start_url)) return true;
    if (cfg.allow_google_auth && starts_with(uri, cfg.auth_url)) return true;
    return false;
}

// يعيد الرابط الآمن للتحميل في حال محاولة الخروج عن Gemini
inline const char* resolve_target_uri(const char* requested_uri, const BrowserConfig& cfg) {
    return is_uri_allowed(requested_uri, cfg) ? requested_uri : cfg.start_url;
}

// دوال ربط الواجهة (تُستدعى من طبقة المنصة/GTK/WebKit أو غلاف PS4)
using HideWidgetFn = void (*)(void* widget);
using LoadUriFn    = void (*)(void* webview, const char* uri);

inline void apply_gemini_only_mode(UiHandles& ui,
                                   const BrowserConfig& cfg,
                                   HideWidgetFn hide_fn,
                                   LoadUriFn load_fn) {
    if (cfg.hide_all_chrome && hide_fn) {
        if (ui.header_bar) hide_fn(ui.header_bar);
        if (ui.toolbar)    hide_fn(ui.toolbar);
        if (ui.sidebar)    hide_fn(ui.sidebar);
        if (ui.tab_bar)    hide_fn(ui.tab_bar);
        if (ui.status_bar) hide_fn(ui.status_bar);
    }

    if (ui.webview && load_fn) {
        load_fn(ui.webview, cfg.start_url);
    }
}

} // namespace gemini_pkg
