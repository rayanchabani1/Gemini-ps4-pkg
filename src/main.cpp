#include "config.h"
#include "browser.h"

#include <cstdio>

namespace {

void platform_hide_widget(void* widget) {
    (void)widget;
    // اربط هنا دالة الإخفاء الخاصة بالمنصة/الواجهة (مثل gtk_widget_hide)
}

void platform_load_uri(void* webview, const char* uri) {
    (void)webview;
    std::printf("[gemini-pkg] Loading URI: %s\n", uri ? uri : "");
    // اربط هنا دالة التحميل الخاصة بالمنصة (مثل webkit_web_view_load_uri)
}

} // namespace

int main() {
    gemini_pkg::BrowserConfig cfg{};
    cfg.start_url            = gemini_pkg::config::kStartUrl;
    cfg.auth_url             = gemini_pkg::config::kAuthUrl;
    cfg.allow_google_auth    = gemini_pkg::config::kAllowGoogleAuth;
    cfg.block_popups         = gemini_pkg::config::kBlockPopups;
    cfg.hide_all_chrome      = gemini_pkg::config::kHideAllChrome;
    cfg.disable_context_menu = gemini_pkg::config::kDisableContextMenu;

    gemini_pkg::UiHandles ui{};
    gemini_pkg::apply_gemini_only_mode(ui, cfg, platform_hide_widget, platform_load_uri);

    std::printf("[gemini-pkg] App: %s | Title ID: %s | Version: %s\n",
                gemini_pkg::config::kAppName,
                gemini_pkg::config::kTitleId,
                gemini_pkg::config::kVersion);

    return 0;
}
