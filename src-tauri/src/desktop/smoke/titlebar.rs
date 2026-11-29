//! Native title-bar checks; the parent provides an isolated graphical session.
use super::*;
use gtk::prelude::*;

fn button(widget: &gtk::Widget, name: &str) -> Option<gtk::Button> {
    if let Some(button) = widget.downcast_ref::<gtk::Button>()
        && button.style_context().has_class(name)
    {
        return Some(button.clone());
    }
    let mut found = None;
    if let Some(container) = widget.downcast_ref::<gtk::Container>() {
        container.forall(|child| {
            if found.is_none() {
                found = button(child, name);
            }
        });
    }
    found
}

// GTK widgets stay on the UI thread.
pub(super) async fn activate(app: &tauri::AppHandle, action: &'static str) {
    loop {
        let (send, receive) = tokio::sync::oneshot::channel();
        let handle = app.clone();
        app.run_on_main_thread(move || {
            let window = handle
                .get_webview_window("main")
                .unwrap()
                .gtk_window()
                .unwrap();
            let snapshot = crate::desktop::titlebar::header(&window).map(|header| {
                let height = header.allocated_height();
                let compact = header
                    .style_context()
                    .has_class("stream-gui-compact-titlebar");
                let subtitle = header.has_subtitle();
                // Ready precedes Wayland's first frame allocation. Wait until
                // the compositor lays out the controls before activating one.
                let control = button(header.upcast_ref(), action);
                if height > 1
                    && let Some(control) = &control
                {
                    control.emit_clicked();
                }
                (height, compact, subtitle, control.is_some())
            });
            let _ = send.send(snapshot);
        })
        .unwrap();
        let (height, compact, subtitle, has_control) = receive
            .await
            .unwrap()
            .expect("GTK's native Wayland title bar");
        if height <= 1 {
            tokio::time::sleep(Duration::from_millis(10)).await;
            continue;
        }
        assert!(compact, "Wayland title bar must get the compact style");
        assert!(!subtitle, "Wayland title bar must omit the subtitle row");
        assert!(
            (28..=36).contains(&height),
            "expected a compact title bar, got {height}px"
        );
        assert!(has_control, "missing native {action} control");
        return;
    }
}

pub(super) async fn check_maximize(app: &tauri::AppHandle) {
    activate(app, "maximize").await;
    let window = app.get_webview_window("main").unwrap();
    wait_until(|| window.is_maximized().unwrap_or(false)).await;
    activate(app, "maximize").await;
    wait_until(|| !window.is_maximized().unwrap_or(true)).await;
}
