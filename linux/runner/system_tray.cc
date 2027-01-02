#include "system_tray.h"

#include <gdk/gdkwayland.h>

#include <cstring>
#include <initializer_list>

namespace {

constexpr char kChannelName[] = "com.jmdev.app.desktop_control/system_tray";
constexpr char kUpdateMethod[] = "update";
constexpr char kToggleServerMethod[] = "toggleServer";

const gchar* LookUpLabel(FlValue* labels, const char* key) {
  FlValue* label = fl_value_lookup_string(labels, key);
  if (label == nullptr || fl_value_get_type(label) != FL_VALUE_TYPE_STRING) {
    return "";
  }
  return fl_value_get_string(label);
}

gboolean DestroyWindow(gpointer window) {
  gtk_widget_destroy(GTK_WIDGET(window));
  return G_SOURCE_REMOVE;
}

}  // namespace

// GTK deprecated GtkStatusIcon in favor of a library that not every desktop
// installs. It is still what every X11 tray understands, but it does nothing on
// Wayland, where that library is used instead.
G_GNUC_BEGIN_IGNORE_DEPRECATIONS

SystemTray::SystemTray(GtkWindow* window, FlBinaryMessenger* messenger)
    : window_(window),
      icon_(gtk_status_icon_new_from_icon_name(APPLICATION_ID)),
      menu_(gtk_menu_new()),
      open_item_(gtk_menu_item_new_with_label("")),
      toggle_server_item_(gtk_menu_item_new_with_label("")),
      quit_item_(gtk_menu_item_new_with_label("")) {
  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  channel_ =
      fl_method_channel_new(messenger, kChannelName, FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(channel_, HandleMethodCall, this,
                                            nullptr);

  // Hidden until the application sends the texts in the user's language.
  gtk_status_icon_set_visible(icon_, FALSE);
  g_object_ref_sink(menu_);
  for (GtkWidget* item : {open_item_, toggle_server_item_, quit_item_}) {
    gtk_menu_shell_append(GTK_MENU_SHELL(menu_), item);
  }
  gtk_widget_show_all(menu_);
  if (GDK_IS_WAYLAND_DISPLAY(gdk_display_get_default())) {
    indicator_.reset(AppIndicator::Create(
        menu_,
        [](gpointer self) {
          static_cast<SystemTray*>(self)->HandleAvailabilityChanged();
        },
        this));
  }

  g_signal_connect_swapped(
      icon_, "activate",
      G_CALLBACK(+[](SystemTray* self) { self->ShowWindow(); }), this);
  g_signal_connect(icon_, "popup-menu", G_CALLBACK(HandlePopupMenu), this);
  g_signal_connect(icon_, "notify::embedded",
                   G_CALLBACK(HandleEmbeddedChanged), this);
  g_signal_connect_swapped(
      open_item_, "activate",
      G_CALLBACK(+[](SystemTray* self) { self->ShowWindow(); }), this);
  g_signal_connect(toggle_server_item_, "activate",
                   G_CALLBACK(HandleToggleServer), this);
  g_signal_connect(quit_item_, "activate", G_CALLBACK(HandleQuit), this);
  g_signal_connect(window_, "delete-event", G_CALLBACK(HandleClose), this);
  g_signal_connect(window_, "window-state-event",
                   G_CALLBACK(HandleWindowState), this);
}

SystemTray::~SystemTray() {
  g_signal_handlers_disconnect_by_data(window_, this);
  g_signal_handlers_disconnect_by_data(icon_, this);
  fl_method_channel_set_method_call_handler(channel_, nullptr, nullptr,
                                            nullptr);
  indicator_.reset();
  g_object_unref(icon_);
  gtk_widget_destroy(menu_);
  g_object_unref(menu_);
  g_object_unref(channel_);
}

void SystemTray::ShowWindow() {
  gtk_window_deiconify(window_);
  gtk_widget_show(GTK_WIDGET(window_));
  gtk_window_present(window_);
}

void SystemTray::HandleMethodCall(FlMethodChannel* channel, FlMethodCall* call,
                                  gpointer user_data) {
  if (strcmp(fl_method_call_get_name(call), kUpdateMethod) != 0) {
    fl_method_call_respond_not_implemented(call, nullptr);
    return;
  }
  static_cast<SystemTray*>(user_data)->Update(fl_method_call_get_args(call));
  fl_method_call_respond_success(call, nullptr, nullptr);
}

void SystemTray::Update(FlValue* labels) {
  gtk_menu_item_set_label(GTK_MENU_ITEM(open_item_),
                          LookUpLabel(labels, "open"));
  gtk_menu_item_set_label(GTK_MENU_ITEM(toggle_server_item_),
                          LookUpLabel(labels, "toggleServer"));
  gtk_menu_item_set_label(GTK_MENU_ITEM(quit_item_),
                          LookUpLabel(labels, "quit"));
  gtk_status_icon_set_tooltip_text(icon_, LookUpLabel(labels, "tooltip"));
  gtk_status_icon_set_visible(icon_, TRUE);
  if (indicator_ != nullptr) {
    indicator_->Show(LookUpLabel(labels, "tooltip"));
  }
}

bool SystemTray::IsAvailable() const {
  if (indicator_ != nullptr) {
    return indicator_->IsConnected();
  }
  return gtk_status_icon_is_embedded(icon_);
}

gboolean SystemTray::HandleClose(GtkWidget* window, GdkEvent* event,
                                 gpointer user_data) {
  if (!static_cast<SystemTray*>(user_data)->IsAvailable()) {
    return GDK_EVENT_PROPAGATE;
  }
  gtk_widget_hide(window);
  return GDK_EVENT_STOP;
}

gboolean SystemTray::HandleWindowState(GtkWidget* window,
                                       GdkEventWindowState* event,
                                       gpointer user_data) {
  const bool was_minimized =
      (event->changed_mask & event->new_window_state &
       GDK_WINDOW_STATE_ICONIFIED) != 0;
  if (was_minimized && static_cast<SystemTray*>(user_data)->IsAvailable()) {
    gtk_widget_hide(window);
  }
  return GDK_EVENT_PROPAGATE;
}

// Without the icon there would be no way back to a hidden window.
void SystemTray::HandleAvailabilityChanged() {
  if (!IsAvailable() && !gtk_widget_get_visible(GTK_WIDGET(window_))) {
    ShowWindow();
  }
}

void SystemTray::HandleEmbeddedChanged(GObject* icon, GParamSpec* property,
                                       gpointer user_data) {
  static_cast<SystemTray*>(user_data)->HandleAvailabilityChanged();
}

void SystemTray::HandlePopupMenu(GtkStatusIcon* icon, guint button, guint time,
                                 gpointer user_data) {
  gtk_menu_popup(GTK_MENU(static_cast<SystemTray*>(user_data)->menu_), nullptr,
                 nullptr, gtk_status_icon_position_menu, icon, button, time);
}

void SystemTray::HandleToggleServer(GtkMenuItem* item, gpointer user_data) {
  fl_method_channel_invoke_method(static_cast<SystemTray*>(user_data)->channel_,
                                  kToggleServerMethod, nullptr, nullptr,
                                  nullptr, nullptr);
}

// The menu belongs to this object, which goes away with the window, so it has
// to finish handling the click first.
void SystemTray::HandleQuit(GtkMenuItem* item, gpointer user_data) {
  g_idle_add(DestroyWindow, static_cast<SystemTray*>(user_data)->window_);
}

G_GNUC_END_IGNORE_DEPRECATIONS
