#ifndef RUNNER_APP_INDICATOR_H_
#define RUNNER_APP_INDICATOR_H_

#include <gtk/gtk.h>

// Icon in the tray of the desktops that follow the StatusNotifierItem
// specification, the only kind there is on Wayland. Its library is loaded when
// it is needed, so that the application also starts where it is not installed.
class AppIndicator {
 public:
  using ChangeCallback = void (*)(gpointer user_data);

  // Returns null when the library is not installed. Calls |on_change| when a
  // tray appears or goes away.
  static AppIndicator* Create(GtkWidget* menu, ChangeCallback on_change,
                              gpointer user_data);
  ~AppIndicator();

  AppIndicator(const AppIndicator&) = delete;
  AppIndicator& operator=(const AppIndicator&) = delete;

  void Show(const char* title);

  // Whether a tray is showing the icon.
  bool IsConnected() const;

 private:
  AppIndicator(void* library, GObject* indicator, ChangeCallback on_change,
               gpointer user_data);

  static void HandleConnectionChanged(GObject* indicator, gboolean connected,
                                      gpointer user_data);

  void* library_;
  GObject* indicator_;
  ChangeCallback on_change_;
  gpointer user_data_;
};

#endif  // RUNNER_APP_INDICATOR_H_
