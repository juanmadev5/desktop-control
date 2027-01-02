#ifndef RUNNER_SYSTEM_TRAY_H_
#define RUNNER_SYSTEM_TRAY_H_

#include <flutter_linux/flutter_linux.h>
#include <gtk/gtk.h>

#include <memory>

#include "app_indicator.h"

// Icon in the system tray that keeps the server running while the window is
// hidden. Where there is no tray, the window closes and minimizes as usual,
// because it could not be brought back.
class SystemTray {
 public:
  SystemTray(GtkWindow* window, FlBinaryMessenger* messenger);
  ~SystemTray();

  SystemTray(const SystemTray&) = delete;
  SystemTray& operator=(const SystemTray&) = delete;

  void ShowWindow();

 private:
  static void HandleMethodCall(FlMethodChannel* channel, FlMethodCall* call,
                               gpointer user_data);
  static gboolean HandleClose(GtkWidget* window, GdkEvent* event,
                              gpointer user_data);
  static gboolean HandleWindowState(GtkWidget* window,
                                    GdkEventWindowState* event,
                                    gpointer user_data);
  static void HandleEmbeddedChanged(GObject* icon, GParamSpec* property,
                                    gpointer user_data);
  static void HandlePopupMenu(GtkStatusIcon* icon, guint button, guint time,
                              gpointer user_data);
  static void HandleToggleServer(GtkMenuItem* item, gpointer user_data);
  static void HandleQuit(GtkMenuItem* item, gpointer user_data);

  void Update(FlValue* labels);
  bool IsAvailable() const;
  void HandleAvailabilityChanged();

  GtkWindow* window_;
  FlMethodChannel* channel_;
  GtkStatusIcon* icon_;
  std::unique_ptr<AppIndicator> indicator_;
  GtkWidget* menu_;
  GtkWidget* open_item_;
  GtkWidget* toggle_server_item_;
  GtkWidget* quit_item_;
};

#endif  // RUNNER_SYSTEM_TRAY_H_
