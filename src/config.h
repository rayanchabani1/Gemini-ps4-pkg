#pragma once

// إعدادات التطبيق والحزمة (تُعدَّل حسب الحاجة قبل البناء)
#ifndef GEMINI_PKG_TITLE_ID
#define GEMINI_PKG_TITLE_ID "GMNI00001"
#endif

#ifndef GEMINI_PKG_APP_NAME
#define GEMINI_PKG_APP_NAME "Gemini"
#endif

#ifndef GEMINI_PKG_VERSION
#define GEMINI_PKG_VERSION "01.00"
#endif

#ifndef GEMINI_URL
#define GEMINI_URL "https://gemini.google.com"
#endif

#ifndef GOOGLE_AUTH_URL
#define GOOGLE_AUTH_URL "https://accounts.google.com"
#endif

#ifndef GEMINI_PKG_CSS_PATH
#define GEMINI_PKG_CSS_PATH "assets/app.css"
#endif

namespace gemini_pkg::config {

inline constexpr const char* kTitleId       = GEMINI_PKG_TITLE_ID;
inline constexpr const char* kAppName       = GEMINI_PKG_APP_NAME;
inline constexpr const char* kVersion       = GEMINI_PKG_VERSION;
inline constexpr const char* kStartUrl      = GEMINI_URL;
inline constexpr const char* kAuthUrl       = GOOGLE_AUTH_URL;
inline constexpr const char* kCssPath       = GEMINI_PKG_CSS_PATH;

inline constexpr bool kAllowGoogleAuth     = true;
inline constexpr bool kBlockPopups         = true;
inline constexpr bool kHideAllChrome       = true;
inline constexpr bool kDisableContextMenu  = true;

} // namespace gemini_pkg::config
