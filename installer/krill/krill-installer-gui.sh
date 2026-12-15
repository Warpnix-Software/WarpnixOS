#!/bin/sh
# GUI launcher for the Krill (eggs) system installer.
# Opens only when running in a live CD/ISO environment (use --force to test on an installed system).

set -eu

FORCE=0
for arg in "$@"; do
    case "$arg" in
        --force|--test) FORCE=1 ;;
    esac
done

is_live() {
    for p in \
        /lib/live/mount \
        /run/live/rootfs/filesystem.squashfs \
        /lib/live/mount/rootfs/filesystem.squashfs \
        /live/aufs \
        /media/root-rw \
        /run/archiso/airootfs \
        /run/miso/sfs/livefs \
        /run/rootfsbase
    do
        if command -v mountpoint >/dev/null 2>&1; then
            if mountpoint -q "$p" 2>/dev/null; then
                return 0
            fi
        elif [ -e "$p" ]; then
            # Fallback when mountpoint(1) is unavailable.
            return 0
        fi
    done
    return 1
}

# Only run in a live environment, unless forced for testing.
if [ "$FORCE" -ne 1 ] && [ "${KRILL_GUI_FORCE:-0}" != "1" ]; then
    if ! is_live; then
        exit 0
    fi
fi

# Need a graphical session.
if [ -z "${DISPLAY:-}" ] && [ -z "${WAYLAND_DISPLAY:-}" ]; then
    echo "krill-installer-gui: no graphical session detected (set DISPLAY/WAYLAND_DISPLAY)." >&2
    exit 1
fi

TITLE="WarpnixOS Installer"
TEXT="Welcome to the WarpnixOS Live Environment.

Would you like to launch the installer now?"

find_icon() {
    for icon in \
        /usr/lib/penguins-eggs/assets/krill.svg \
        /usr/share/icons/krill.svg \
        /usr/lib/penguins-eggs/assets/eggs.png \
        /usr/share/icons/eggs.png \
        /usr/share/pixmaps/krill.svg \
        /usr/share/pixmaps/eggs.png
    do
        if [ -f "$icon" ]; then
            printf '%s\n' "$icon"
            return 0
        fi
    done
    return 1
}

launch_installer() {
    if command -v x-terminal-emulator >/dev/null 2>&1; then
        x-terminal-emulator -e "sudo eggs krill"
    elif command -v xterm >/dev/null 2>&1; then
        xterm -e "sudo eggs krill"
    elif command -v konsole >/dev/null 2>&1; then
        konsole -e sudo eggs krill
    elif command -v xfce4-terminal >/dev/null 2>&1; then
        xfce4-terminal -e "sudo eggs krill"
    elif command -v gnome-terminal >/dev/null 2>&1; then
        gnome-terminal -- sudo eggs krill
    else
        if command -v zenity >/dev/null 2>&1; then
            zenity --error --title="$TITLE" --text="No terminal emulator found to launch the Krill installer."
        elif command -v kdialog >/dev/null 2>&1; then
            kdialog --error "No terminal emulator found to launch the Krill installer." --title "$TITLE"
        else
            echo "krill-installer-gui: no terminal emulator found to launch the Krill installer." >&2
        fi
        exit 1
    fi
}

show_gui_gtk() {
    ICON_PATH="$(find_icon || true)"
    python3 - "$ICON_PATH" <<'PY'
import os, sys

icon_path = sys.argv[1] if len(sys.argv) > 1 else ""
try:
    import gi
    gi.require_version("Gtk", "3.0")
    from gi.repository import Gtk, Gdk, Pango
except Exception:
    sys.exit(2)

CSS = b"""
window {
    background-image: linear-gradient(180deg,
        #1a4a6a 0%,
        #0c2f4a 18%,
        #071d31 45%,
        #0a2a3f 70%,
        #133a52 100%);
}

.main-panel {
    background-image: linear-gradient(180deg,
        rgba(120, 200, 255, 0.18) 0%,
        rgba(40, 110, 160, 0.10) 40%,
        rgba(10, 40, 70, 0.18) 100%);
    border-radius: 14px;
    border: 1px solid rgba(170, 230, 255, 0.35);
    box-shadow: 0 0 18px rgba(80, 200, 255, 0.18);
}

.title-label {
    color: #eef9ff;
    text-shadow: 0 1px 3px rgba(0, 0, 0, 0.9), 0 0 12px rgba(120, 220, 255, 0.35);
}

.subtitle-label {
    color: #d7efff;
    text-shadow: 0 1px 2px rgba(0, 0, 0, 0.8);
}

.body-label {
    color: #b9d9ee;
    text-shadow: 0 1px 2px rgba(0, 0, 0, 0.7);
}

.manual-box {
    background-image: linear-gradient(180deg,
        rgba(255, 255, 255, 0.10) 0%,
        rgba(120, 190, 230, 0.06) 50%,
        rgba(0, 0, 0, 0.18) 100%);
    border-radius: 8px;
    border: 1px solid rgba(160, 220, 255, 0.22);
    padding: 10px 12px;
}

.manual-label {
    color: #cfeaf8;
    text-shadow: 0 1px 2px rgba(0, 0, 0, 0.7);
}

.command-label {
    color: #eaffff;
    font-family: monospace;
    background-image: linear-gradient(180deg, rgba(0, 30, 50, 0.65), rgba(0, 15, 30, 0.85));
    border-radius: 6px;
    border: 1px solid rgba(140, 220, 255, 0.25);
    padding: 8px 10px;
}

button {
    min-height: 34px;
    min-width: 110px;
    border-radius: 8px;
    border: 1px solid rgba(170, 230, 255, 0.35);
    color: #ecfaff;
    text-shadow: 0 1px 2px rgba(0, 0, 0, 0.8);
    background-image: linear-gradient(180deg,
        rgba(130, 180, 210, 0.28) 0%,
        rgba(60, 110, 150, 0.22) 45%,
        rgba(20, 55, 85, 0.35) 55%,
        rgba(60, 130, 170, 0.28) 100%);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.35);
}

button:hover {
    background-image: linear-gradient(180deg,
        rgba(160, 210, 240, 0.38) 0%,
        rgba(80, 140, 180, 0.30) 45%,
        rgba(30, 75, 110, 0.42) 55%,
        rgba(90, 170, 210, 0.36) 100%);
    border-color: rgba(200, 245, 255, 0.55);
}

button:active {
    background-image: linear-gradient(180deg,
        rgba(30, 70, 100, 0.45) 0%,
        rgba(60, 130, 170, 0.30) 100%);
}

button.suggested-action {
    border: 1px solid rgba(180, 255, 220, 0.55);
    color: #f2fffb;
    background-image: linear-gradient(180deg,
        #8fe8b8 0%,
        #3fcb86 18%,
        #1a9a5a 48%,
        #147a4a 52%,
        #47d98f 100%);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.65), 0 0 10px rgba(80, 255, 170, 0.25);
}

button.suggested-action:hover {
    background-image: linear-gradient(180deg,
        #b2f2ce 0%,
        #5fdda0 18%,
        #27b06a 48%,
        #1a8f57 52%,
        #6ae8a8 100%);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.75), 0 0 14px rgba(100, 255, 180, 0.35);
}

button.suggested-action:active {
    background-image: linear-gradient(180deg,
        #1a8f57 0%,
        #3fcb86 100%);
}

.footer-label {
    color: #9fc3da;
}
"""

class InstallerWindow(Gtk.Window):
    def __init__(self):
        super().__init__(title="WarpnixOS Installer")
        self.set_border_width(18)
        self.set_resizable(False)
        self.set_position(Gtk.WindowPosition.CENTER)
        self.set_default_size(560, -1)
        self.set_keep_above(True)
        self.result = 1

        if icon_path and os.path.exists(icon_path):
            try:
                self.set_icon_from_file(icon_path)
            except Exception:
                pass

        screen = Gdk.Screen.get_default()
        provider = Gtk.CssProvider()
        try:
            provider.load_from_data(CSS)
            Gtk.StyleContext.add_provider_for_screen(
                screen, provider, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION
            )
        except Exception:
            pass

        outer = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=0)
        self.add(outer)

        panel = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=0)
        panel.get_style_context().add_class("main-panel")
        outer.pack_start(panel, True, True, 0)

        header = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=18)
        header.set_border_width(24)
        panel.pack_start(header, False, False, 0)

        icon_widget = None
        if icon_path and os.path.exists(icon_path):
            try:
                from gi.repository import GdkPixbuf
                pixbuf = GdkPixbuf.Pixbuf.new_from_file_at_scale(icon_path, 84, 84, True)
                icon_widget = Gtk.Image.new_from_pixbuf(pixbuf)
            except Exception:
                icon_widget = None
        if icon_widget is None:
            icon_widget = Gtk.Image.new_from_icon_name("system-software-install", Gtk.IconSize.DIALOG)
            icon_widget.set_pixel_size(72)
        icon_widget.set_valign(Gtk.Align.START)
        header.pack_start(icon_widget, False, False, 0)

        text_box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=10)
        header.pack_start(text_box, True, True, 0)

        title = Gtk.Label()
        title.set_xalign(0)
        title.set_line_wrap(True)
        title.set_max_width_chars(44)
        title.set_markup("<span size='xx-large' weight='bold'>Welcome to the WarpnixOS Live Environment</span>")
        title.get_style_context().add_class("title-label")
        text_box.pack_start(title, False, False, 0)

        subtitle = Gtk.Label(label="Would you like to launch the installer now?")
        subtitle.set_xalign(0)
        subtitle.set_line_wrap(True)
        subtitle.set_max_width_chars(44)
        subtitle.get_style_context().add_class("subtitle-label")
        text_box.pack_start(subtitle, False, False, 0)

        body = Gtk.Label(
            label="You can explore the live session first, or install WarpnixOS to your disk when you're ready."
        )
        body.set_xalign(0)
        body.set_line_wrap(True)
        body.set_max_width_chars(46)
        body.get_style_context().add_class("body-label")
        text_box.pack_start(body, False, False, 2)

        manual_box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8)
        manual_box.get_style_context().add_class("manual-box")
        manual_box.set_margin_top(10)
        text_box.pack_start(manual_box, False, False, 0)

        manual = Gtk.Label(label="To launch the installer manually, open a terminal and run:")
        manual.set_xalign(0)
        manual.set_line_wrap(True)
        manual.set_max_width_chars(46)
        manual.get_style_context().add_class("manual-label")
        manual_box.pack_start(manual, False, False, 0)

        cmd = Gtk.Label(label="sudo eggs krill")
        cmd.set_xalign(0)
        cmd.set_selectable(True)
        cmd.get_style_context().add_class("command-label")
        manual_box.pack_start(cmd, False, False, 0)

        sep = Gtk.Separator(orientation=Gtk.Orientation.HORIZONTAL)
        sep.set_margin_start(18)
        sep.set_margin_end(18)
        panel.pack_start(sep, False, False, 0)

        actions = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=10)
        actions.set_border_width(18)
        panel.pack_start(actions, False, False, 0)

        hint = Gtk.Label(label="Krill installer (TUI)")
        hint.set_xalign(0)
        hint.get_style_context().add_class("footer-label")
        actions.pack_start(hint, False, False, 0)

        spacer = Gtk.Box()
        actions.pack_start(spacer, True, True, 0)

        later = Gtk.Button(label="Later")
        later.connect("clicked", self.on_later)
        actions.pack_end(later, False, False, 0)

        install = Gtk.Button(label="Install Now")
        install.get_style_context().add_class("suggested-action")
        install.connect("clicked", self.on_install)
        actions.pack_end(install, False, False, 0)

        self.connect("destroy", Gtk.main_quit)
        self.connect("key-press-event", self.on_key)
        install.grab_focus()

    def on_install(self, _btn):
        self.result = 0
        Gtk.main_quit()

    def on_later(self, _btn):
        self.result = 1
        Gtk.main_quit()

    def on_key(self, _widget, event):
        if event.keyval == Gdk.KEY_Escape:
            self.on_later(None)
        elif event.keyval in (Gdk.KEY_Return, Gdk.KEY_KP_Enter):
            self.on_install(None)

win = InstallerWindow()
win.show_all()
Gtk.main()
sys.exit(win.result)
PY
}

if command -v python3 >/dev/null 2>&1; then
    if show_gui_gtk; then
        launch_installer
        exit 0
    else
        rc=$?
        # rc=1 means user chose Later; rc=2 means GTK unavailable; other = error.
        if [ "$rc" -eq 1 ]; then
            exit 0
        fi
    fi
fi

if command -v zenity >/dev/null 2>&1; then
    if zenity --question \
        --title="$TITLE" \
        --width=460 \
        --ok-label="Install Now" \
        --cancel-label="Later" \
        --text="$TEXT\n\nTo launch the installer manually, open a terminal and run:\nsudo eggs krill"; then
        launch_installer
    fi
    exit 0
fi

if command -v kdialog >/dev/null 2>&1; then
    if kdialog --title "$TITLE" --yesno "$TEXT\n\nTo launch the installer manually, open a terminal and run:\nsudo eggs krill" --yes-label "Install Now" --no-label "Later"; then
        launch_installer
    fi
    exit 0
fi

# No GUI dialog tool available: fall back to launching directly in a terminal.
launch_installer
