//! Compact GTK's native Wayland title bar while keeping its window controls.
use gtk::prelude::*;
use tauri::Manager;

pub(super) fn header(window: &gtk::ApplicationWindow) -> Option<gtk::HeaderBar> {
    // The titlebar getter only exposes custom title bars. GTK creates its
    // own HeaderBar as an internal child when it realizes the Wayland window.
    let mut header = None;
    window.forall(|child| {
        if child.style_context().has_class("default-decoration") {
            header = child.clone().downcast().ok();
        }
    });
    header
}

pub(super) fn configure(app: &tauri::App) -> tauri::Result<()> {
    let Some(window) = app.get_webview_window("main") else {
        return Ok(());
    };
    let native = window.gtk_window()?;
    if !native.display().backend().is_wayland() {
        return Ok(());
    }

    let provider = gtk::CssProvider::new();
    provider.load_from_data(
        b".stream-gui-compact-titlebar { min-height: 28px; padding: 0; }\
          .stream-gui-compact-titlebar button.titlebutton { min-height: 24px; min-width: 24px; padding: 0; margin: 0; }",
    ).map_err(|error| tauri::Error::Anyhow(error.into()))?;
    if let Some(screen) = GtkWindowExt::screen(&native) {
        gtk::StyleContext::add_provider_for_screen(
            &screen,
            &provider,
            gtk::STYLE_PROVIDER_PRIORITY_APPLICATION,
        );
    }
    let style_header = |window: &gtk::ApplicationWindow| {
        if let Some(header) = header(window) {
            header
                .style_context()
                .add_class("stream-gui-compact-titlebar");
        }
    };
    style_header(&native);
    native.connect_realize(style_header);
    Ok(())
}
