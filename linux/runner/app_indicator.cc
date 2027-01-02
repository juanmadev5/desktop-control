#include "app_indicator.h"

#include <dlfcn.h>

namespace {

constexpr char kLibrary[] = "libayatana-appindicator3.so.1";
constexpr char kIconSize[] = "64x64";

// Values of AppIndicatorCategory and AppIndicatorStatus.
constexpr int kApplicationStatus = 0;
constexpr int kActive = 1;

using NewFunction = GObject* (*)(const gchar* id, const gchar* icon_name,
                                 int category);
using SetMenuFunction = void (*)(GObject* indicator, GtkMenu* menu);
using SetStatusFunction = void (*)(GObject* indicator, int status);
using SetTextFunction = void (*)(GObject* indicator, const gchar* text);

template <typename Function>
Function LookUp(void* library, const char* name) {
  return reinterpret_cast<Function>(dlsym(library, name));
}

// The file of the icon, because trays cannot look up by name the ones in the
// bundle. Falls back to the name, which works once it is installed.
gchar* FindIcon() {
  g_autofree gchar* executable = g_file_read_link("/proc/self/exe", nullptr);
  if (executable == nullptr) {
    return g_strdup(APPLICATION_ID);
  }
  g_autofree gchar* bundle = g_path_get_dirname(executable);
  return g_build_filename(bundle, "data", "icons", "hicolor", kIconSize, "apps",
                          APPLICATION_ID ".png", nullptr);
}

}  // namespace

AppIndicator* AppIndicator::Create(GtkWidget* menu, ChangeCallback on_change,
                                   gpointer user_data) {
  void* library = dlopen(kLibrary, RTLD_NOW | RTLD_LOCAL);
  if (library == nullptr) {
    return nullptr;
  }
  auto create = LookUp<NewFunction>(library, "app_indicator_new");
  auto set_menu = LookUp<SetMenuFunction>(library, "app_indicator_set_menu");
  if (create == nullptr || set_menu == nullptr) {
    dlclose(library);
    return nullptr;
  }
  g_autofree gchar* icon = FindIcon();
  GObject* indicator = create(APPLICATION_ID, icon, kApplicationStatus);
  set_menu(indicator, GTK_MENU(menu));
  return new AppIndicator(library, indicator, on_change, user_data);
}

AppIndicator::AppIndicator(void* library, GObject* indicator,
                           ChangeCallback on_change, gpointer user_data)
    : library_(library),
      indicator_(indicator),
      on_change_(on_change),
      user_data_(user_data) {
  g_signal_connect(indicator_, "connection-changed",
                   G_CALLBACK(HandleConnectionChanged), this);
}

// The library stays loaded because GObject never forgets its types.
AppIndicator::~AppIndicator() {
  g_signal_handlers_disconnect_by_data(indicator_, this);
  g_object_unref(indicator_);
}

void AppIndicator::Show(const char* title) {
  auto set_title = LookUp<SetTextFunction>(library_, "app_indicator_set_title");
  auto set_status =
      LookUp<SetStatusFunction>(library_, "app_indicator_set_status");
  if (set_title == nullptr || set_status == nullptr) {
    return;
  }
  set_title(indicator_, title);
  set_status(indicator_, kActive);
}

bool AppIndicator::IsConnected() const {
  gboolean is_connected = FALSE;
  g_object_get(indicator_, "connected", &is_connected, nullptr);
  return is_connected;
}

void AppIndicator::HandleConnectionChanged(GObject* indicator,
                                           gboolean connected,
                                           gpointer user_data) {
  auto* self = static_cast<AppIndicator*>(user_data);
  self->on_change_(self->user_data_);
}
