#include "system_tray.h"

#include <flutter/standard_method_codec.h>
#include <shellapi.h>

#include <variant>

#include "resource.h"

namespace {

constexpr char kChannelName[] = "com.jmdev.app.desktop_control/system_tray";
constexpr char kUpdateMethod[] = "update";
constexpr char kToggleServerMethod[] = "toggleServer";

constexpr UINT kIconMessage = WM_APP + 1;
constexpr UINT kIconId = 1;

constexpr UINT_PTR kOpenItem = 1;
constexpr UINT_PTR kToggleServerItem = 2;
constexpr UINT_PTR kQuitItem = 3;

std::wstring ToWide(const std::string& text) {
  if (text.empty()) {
    return std::wstring();
  }
  const int source_length = static_cast<int>(text.size());
  const int length = ::MultiByteToWideChar(CP_UTF8, 0, text.data(),
                                           source_length, nullptr, 0);
  std::wstring wide(length, L'\0');
  ::MultiByteToWideChar(CP_UTF8, 0, text.data(), source_length, wide.data(),
                        length);
  return wide;
}

std::wstring LookUpLabel(const flutter::EncodableMap& labels, const char* key) {
  const auto entry = labels.find(flutter::EncodableValue(std::string(key)));
  if (entry == labels.end()) {
    return std::wstring();
  }
  const auto* label = std::get_if<std::string>(&entry->second);
  return label ? ToWide(*label) : std::wstring();
}

}  // namespace

SystemTray::SystemTray(HWND window, flutter::BinaryMessenger* messenger)
    : window_(window),
      channel_(
          std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
              messenger, kChannelName,
              &flutter::StandardMethodCodec::GetInstance())),
      taskbar_created_message_(::RegisterWindowMessageW(L"TaskbarCreated")) {
  channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
                 result) {
        const auto* labels =
            std::get_if<flutter::EncodableMap>(call.arguments());
        if (call.method_name() != kUpdateMethod || !labels) {
          result->NotImplemented();
          return;
        }
        Update(*labels);
        result->Success();
      });
}

SystemTray::~SystemTray() {
  channel_->SetMethodCallHandler(nullptr);
  if (!has_icon_) {
    return;
  }
  NOTIFYICONDATAW icon = {};
  icon.cbSize = sizeof(icon);
  icon.hWnd = window_;
  icon.uID = kIconId;
  ::Shell_NotifyIconW(NIM_DELETE, &icon);
}

bool SystemTray::HandleMessage(UINT message, WPARAM wparam, LPARAM lparam) {
  if (message == taskbar_created_message_ && has_labels_) {
    has_icon_ = false;
    AddOrModifyIcon();
    // Without the icon there would be no way back to a hidden window.
    if (!has_icon_ && !::IsWindowVisible(window_)) {
      ShowWindowInFront();
    }
    return false;
  }
  switch (message) {
    case WM_CLOSE:
      if (!has_icon_) {
        return false;
      }
      ::ShowWindow(window_, SW_HIDE);
      return true;
    case WM_SIZE:
      if (wparam == SIZE_MINIMIZED && has_icon_) {
        ::ShowWindow(window_, SW_HIDE);
      }
      return false;
    case kIconMessage:
      if (lparam == WM_LBUTTONUP) {
        ShowWindowInFront();
      } else if (lparam == WM_RBUTTONUP) {
        ShowMenu();
      }
      return true;
  }
  return false;
}

void SystemTray::Update(const flutter::EncodableMap& labels) {
  tooltip_ = LookUpLabel(labels, "tooltip");
  open_label_ = LookUpLabel(labels, "open");
  toggle_server_label_ = LookUpLabel(labels, "toggleServer");
  quit_label_ = LookUpLabel(labels, "quit");
  has_labels_ = true;
  AddOrModifyIcon();
}

void SystemTray::AddOrModifyIcon() {
  NOTIFYICONDATAW icon = {};
  icon.cbSize = sizeof(icon);
  icon.hWnd = window_;
  icon.uID = kIconId;
  icon.uFlags = NIF_MESSAGE | NIF_ICON | NIF_TIP;
  icon.uCallbackMessage = kIconMessage;
  icon.hIcon = static_cast<HICON>(::LoadImageW(
      ::GetModuleHandleW(nullptr), MAKEINTRESOURCEW(IDI_APP_ICON), IMAGE_ICON,
      ::GetSystemMetrics(SM_CXSMICON), ::GetSystemMetrics(SM_CYSMICON),
      LR_SHARED));
  ::wcsncpy_s(icon.szTip, tooltip_.c_str(), _TRUNCATE);
  if (has_icon_) {
    ::Shell_NotifyIconW(NIM_MODIFY, &icon);
    return;
  }
  has_icon_ = ::Shell_NotifyIconW(NIM_ADD, &icon) != FALSE;
}

void SystemTray::ShowWindowInFront() {
  ::ShowWindow(window_, ::IsIconic(window_) ? SW_RESTORE : SW_SHOW);
  ::SetForegroundWindow(window_);
}

void SystemTray::ShowMenu() {
  HMENU menu = ::CreatePopupMenu();
  ::AppendMenuW(menu, MF_STRING, kOpenItem, open_label_.c_str());
  ::AppendMenuW(menu, MF_STRING, kToggleServerItem,
                toggle_server_label_.c_str());
  ::AppendMenuW(menu, MF_STRING, kQuitItem, quit_label_.c_str());

  POINT cursor;
  ::GetCursorPos(&cursor);
  // Without this the menu stays open when clicking somewhere else.
  ::SetForegroundWindow(window_);
  const auto chosen_item = static_cast<UINT_PTR>(::TrackPopupMenu(
      menu, TPM_RETURNCMD | TPM_NONOTIFY | TPM_RIGHTBUTTON, cursor.x, cursor.y,
      0, window_, nullptr));
  ::DestroyMenu(menu);

  switch (chosen_item) {
    case kOpenItem:
      ShowWindowInFront();
      break;
    case kToggleServerItem:
      channel_->InvokeMethod(kToggleServerMethod, nullptr);
      break;
    case kQuitItem:
      ::PostMessageW(window_, kQuitMessage, 0, 0);
      break;
  }
}
