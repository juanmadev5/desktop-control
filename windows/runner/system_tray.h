#ifndef RUNNER_SYSTEM_TRAY_H_
#define RUNNER_SYSTEM_TRAY_H_

#include <windows.h>

#include <flutter/binary_messenger.h>
#include <flutter/encodable_value.h>
#include <flutter/method_channel.h>

#include <memory>
#include <string>

// Icon in the notification area that keeps the server running while the window
// is hidden. Without the icon, the window closes and minimizes as usual,
// because it could not be brought back.
class SystemTray {
 public:
  // Posted to the window when quitting is chosen. The window destroys itself,
  // and this object with it, once the menu has finished.
  static constexpr UINT kQuitMessage = WM_APP + 2;

  SystemTray(HWND window, flutter::BinaryMessenger* messenger);
  ~SystemTray();

  SystemTray(const SystemTray&) = delete;
  SystemTray& operator=(const SystemTray&) = delete;

  // Returns whether the message needs no further handling.
  bool HandleMessage(UINT message, WPARAM wparam, LPARAM lparam);

 private:
  void Update(const flutter::EncodableMap& labels);
  void AddOrModifyIcon();
  void ShowWindowInFront();
  void ShowMenu();

  HWND window_;
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> channel_;

  // Broadcast when the taskbar restarts, which drops every icon.
  UINT taskbar_created_message_;
  bool has_icon_ = false;
  bool has_labels_ = false;
  std::wstring tooltip_;
  std::wstring open_label_;
  std::wstring toggle_server_label_;
  std::wstring quit_label_;
};

#endif  // RUNNER_SYSTEM_TRAY_H_
