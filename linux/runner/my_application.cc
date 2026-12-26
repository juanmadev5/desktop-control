#include "my_application.h"

#include <flutter_linux/flutter_linux.h>

#include "flutter/generated_plugin_registrant.h"
#include "system_tray.h"

struct _MyApplication {
  GtkApplication parent_instance;
  char** dart_entrypoint_arguments;
  GtkWindow* window;
  SystemTray* system_tray;
};

// The content is a single narrow column, so a larger window would be empty.
static const int kDefaultWidth = 480;
static const int kDefaultHeight = 720;
static const int kMinWidth = 360;
static const int kMinHeight = 480;
static const int kMaxWidth = 640;
static const int kMaxHeight = 900;

static const char kRendererVariable[] = "FLUTTER_LINUX_RENDERER";
static const char kSoftwareRenderer[] = "software";

G_DEFINE_TYPE(MyApplication, my_application, GTK_TYPE_APPLICATION)

// Called when first Flutter frame received.
static void first_frame_cb(MyApplication* self, FlView* view) {
  gtk_widget_show(gtk_widget_get_toplevel(GTK_WIDGET(view)));
}

static void limit_window_size(GtkWindow* window) {
  GdkGeometry geometry = {};
  geometry.min_width = kMinWidth;
  geometry.min_height = kMinHeight;
  geometry.max_width = kMaxWidth;
  geometry.max_height = kMaxHeight;
  gtk_window_set_geometry_hints(
      window, nullptr, &geometry,
      static_cast<GdkWindowHints>(GDK_HINT_MIN_SIZE | GDK_HINT_MAX_SIZE));
}

// Window managers may maximize a window beyond its maximum size, so the action
// is withdrawn as well. Requires the window to be realized.
static void disable_maximize(GtkWindow* window) {
  gdk_window_set_functions(
      gtk_widget_get_window(GTK_WIDGET(window)),
      static_cast<GdkWMFunction>(GDK_FUNC_MOVE | GDK_FUNC_RESIZE |
                                 GDK_FUNC_MINIMIZE | GDK_FUNC_CLOSE));
}

// The window is small and spends most of its life hidden in the system tray, so
// it is drawn by the CPU: OpenGL would keep its memory all that time. Impeller
// has to be off because it aborts without OpenGL.
static FlView* create_software_view(FlDartProject* project) {
  fl_dart_project_set_enable_impeller(project, FALSE);
  g_setenv(kRendererVariable, kSoftwareRenderer, TRUE);
  FlView* view = fl_view_new(project);
  // The browser this application opens would inherit it, and so would any
  // Flutter application started from there.
  g_unsetenv(kRendererVariable);
  return view;
}

static void window_destroy_cb(MyApplication* self) {
  delete self->system_tray;
  self->system_tray = nullptr;
  self->window = nullptr;
}

// Implements GApplication::activate.
static void my_application_activate(GApplication* application) {
  MyApplication* self = MY_APPLICATION(application);

  // Opening the application again shows the window it already has.
  if (self->window != nullptr) {
    self->system_tray->ShowWindow();
    return;
  }

  GtkWindow* window =
      GTK_WINDOW(gtk_application_window_new(GTK_APPLICATION(application)));
  gtk_window_set_default_size(window, kDefaultWidth, kDefaultHeight);
  limit_window_size(window);

  // If you want to use a header bar, uncomment the following lines.
  // Header bars are commonly used in GNOME based desktop environments and
  // allow additional widgets to be added to the title bar.
  // See https://docs.gtk.org/gtk3/class.HeaderBar.html
  // GtkHeaderBar* header_bar = GTK_HEADER_BAR(gtk_header_bar_new());
  // gtk_widget_show(GTK_WIDGET(header_bar));
  // gtk_header_bar_set_show_close_button(header_bar, TRUE);
  // gtk_window_set_titlebar(window, GTK_WIDGET(header_bar));

  gtk_window_set_title(window, "Desktop Control");

  g_autoptr(FlDartProject) project = fl_dart_project_new();
  fl_dart_project_set_dart_entrypoint_arguments(
      project, self->dart_entrypoint_arguments);

  FlView* view = create_software_view(project);
  GdkRGBA background_color;
  // Background defaults to black, override it here if necessary, e.g. #00000000
  // for transparent.
  gdk_rgba_parse(&background_color, "#000000");
  fl_view_set_background_color(view, &background_color);
  gtk_widget_show(GTK_WIDGET(view));
  gtk_container_add(GTK_CONTAINER(window), GTK_WIDGET(view));

  // Flutter quits on the window's delete event. The tray has to connect to it
  // first, which it does by being created before the view is realized.
  self->window = window;
  self->system_tray = new SystemTray(
      window, fl_engine_get_binary_messenger(fl_view_get_engine(view)));
  g_signal_connect_swapped(window, "destroy", G_CALLBACK(window_destroy_cb),
                           self);

  // Show the window when Flutter renders.
  // Requires the view to be realized so we can start rendering.
  g_signal_connect_swapped(view, "first-frame", G_CALLBACK(first_frame_cb),
                           self);
  gtk_widget_realize(GTK_WIDGET(view));
  disable_maximize(window);

  fl_register_plugins(FL_PLUGIN_REGISTRY(view));

  gtk_widget_grab_focus(GTK_WIDGET(view));
}

// Implements GApplication::local_command_line.
static gboolean my_application_local_command_line(GApplication* application,
                                                  gchar*** arguments,
                                                  int* exit_status) {
  MyApplication* self = MY_APPLICATION(application);
  // Strip out the first argument as it is the binary name.
  self->dart_entrypoint_arguments = g_strdupv(*arguments + 1);

  g_autoptr(GError) error = nullptr;
  if (!g_application_register(application, nullptr, &error)) {
    g_warning("Failed to register: %s", error->message);
    *exit_status = 1;
    return TRUE;
  }

  g_application_activate(application);
  *exit_status = 0;

  return TRUE;
}

// Makes the icons of the bundle available under the application ID, also when
// it is not installed in the system.
static void load_icons() {
  g_autofree gchar* executable = g_file_read_link("/proc/self/exe", nullptr);
  if (executable == nullptr) {
    return;
  }
  g_autofree gchar* bundle = g_path_get_dirname(executable);
  g_autofree gchar* icons = g_build_filename(bundle, "data", "icons", nullptr);
  gtk_icon_theme_prepend_search_path(gtk_icon_theme_get_default(), icons);
  gtk_window_set_default_icon_name(APPLICATION_ID);
}

// Implements GApplication::startup.
static void my_application_startup(GApplication* application) {
  G_APPLICATION_CLASS(my_application_parent_class)->startup(application);
  load_icons();
}

// Implements GApplication::shutdown.
static void my_application_shutdown(GApplication* application) {
  // MyApplication* self = MY_APPLICATION(object);

  // Perform any actions required at application shutdown.

  G_APPLICATION_CLASS(my_application_parent_class)->shutdown(application);
}

// Implements GObject::dispose.
static void my_application_dispose(GObject* object) {
  MyApplication* self = MY_APPLICATION(object);
  g_clear_pointer(&self->dart_entrypoint_arguments, g_strfreev);
  G_OBJECT_CLASS(my_application_parent_class)->dispose(object);
}

static void my_application_class_init(MyApplicationClass* klass) {
  G_APPLICATION_CLASS(klass)->activate = my_application_activate;
  G_APPLICATION_CLASS(klass)->local_command_line =
      my_application_local_command_line;
  G_APPLICATION_CLASS(klass)->startup = my_application_startup;
  G_APPLICATION_CLASS(klass)->shutdown = my_application_shutdown;
  G_OBJECT_CLASS(klass)->dispose = my_application_dispose;
}

static void my_application_init(MyApplication* self) {}

MyApplication* my_application_new() {
  // Set the program name to the application ID, which helps various systems
  // like GTK and desktop environments map this running application to its
  // corresponding .desktop file. This ensures better integration by allowing
  // the application to be recognized beyond its binary name.
  g_set_prgname(APPLICATION_ID);

  return MY_APPLICATION(g_object_new(my_application_get_type(),
                                     "application-id", APPLICATION_ID,
                                     nullptr));
}
