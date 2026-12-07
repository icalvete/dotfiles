#!/usr/bin/env python3
"""Aplicaciones fijadas en la barra (waybar), como un dock.

  fijar                 lista las fijadas
  fijar chrome          fija la aplicación cuyo nombre o id contiene «chrome»
  fijar -q chrome       la quita
  fijar --regenerar     rehace la barra a partir de la lista (lo hace link-config.sh)

La lista vive en ~/.config/waybar/fijadas (una aplicación por línea, su id .desktop) y va
en el repo de dotfiles, así que se comparte entre máquinas. Los iconos se buscan en cada
máquina y van a ~/.config/waybar/dock.json, que no va al repo.
"""
import configparser
import json
import os
import subprocess
import sys
from pathlib import Path

HERE = Path(os.environ.get("XDG_CONFIG_HOME", Path.home() / ".config")) / "waybar"
LIST = HERE / "fijadas"
DOCK = HERE / "dock.json"
ICON_THEME = "Yaru-blue-dark"
ICON_SIZE = 22


def data_dirs():
    home = Path(os.environ.get("XDG_DATA_HOME", Path.home() / ".local/share"))
    dirs = os.environ.get("XDG_DATA_DIRS", "/usr/local/share:/usr/share").split(":")
    return [home] + [Path(d) for d in dirs] + [Path("/var/lib/flatpak/exports/share")]


def desktop_files():
    seen = {}
    for d in data_dirs():
        apps = d / "applications"
        if apps.is_dir():
            for f in sorted(apps.glob("*.desktop")):
                seen.setdefault(f.stem, f)
    return seen


def read_entry(path):
    cp = configparser.ConfigParser(interpolation=None, strict=False)
    cp.optionxform = str
    try:
        cp.read(path, encoding="utf-8")
        e = cp["Desktop Entry"]
    except (KeyError, configparser.Error, UnicodeDecodeError):
        return None
    if e.get("NoDisplay", "false").lower() == "true" or e.get("Type") != "Application":
        return None
    return {"name": e.get("Name", path.stem), "icon": e.get("Icon", "")}


def icon_path(icon):
    if not icon:
        return None
    if icon.startswith("/") and Path(icon).exists():
        return icon
    try:
        import gi
        gi.require_version("Gtk", "3.0")
        from gi.repository import Gtk
        theme = Gtk.IconTheme()
        theme.set_custom_theme(ICON_THEME)
        info = theme.lookup_icon(icon, 48, 0)
        return info.get_filename() if info else None
    except Exception:
        return None


def load():
    if not LIST.exists():
        return []
    return [l.strip() for l in LIST.read_text().splitlines() if l.strip() and not l.startswith("#")]


def save(ids):
    LIST.write_text("# Aplicaciones fijadas en la barra; se cambia con «fijar». Una por línea.\n" + "\n".join(ids) + "\n")


def find(term, files):
    term_l = term.lower()
    if term in files:
        return [term]
    hits = []
    for stem, path in files.items():
        e = read_entry(path)
        if e and (term_l in stem.lower() or term_l in e["name"].lower()):
            hits.append(stem)
    return hits


def regenerate():
    files = desktop_files()
    modules, conf = [], {}
    for i, app in enumerate(load()):
        path = files.get(app)
        e = read_entry(path) if path else None
        if not e:
            print(f"aviso: {app} no está instalada aquí; no sale en la barra", file=sys.stderr)
            continue
        key = f"image#fijada{i}"
        modules.append(key)
        icon = icon_path(e["icon"])
        # Sin «interval», waybar 0.15 no llega a pintar la barra si hay módulos image en un grupo.
        conf[key] = {"size": ICON_SIZE, "interval": 3600, "tooltip": True, "on-click": f"cd && gtk-launch {app}"}
        if icon:
            conf[key]["path"] = icon
    conf["group/dock"] = {"orientation": "horizontal", "modules": modules}
    DOCK.write_text(json.dumps(conf, indent=2, ensure_ascii=False) + "\n")
    subprocess.run(["pkill", "-SIGUSR2", "-x", "waybar"], check=False)


def main(argv):
    files = desktop_files()
    ids = load()
    if not argv:
        for a in ids:
            e = read_entry(files[a]) if a in files else None
            print(f"{a}  ({e['name'] if e else 'no instalada aquí'})")
        return 0
    if argv[0] == "--regenerar":
        regenerate()
        return 0
    remove = argv[0] == "-q"
    term = argv[1] if remove else argv[0]
    if remove:
        hits = [a for a in ids if term.lower() in a.lower()]
    else:
        hits = find(term, files)
    if len(hits) != 1:
        print("ninguna coincide" if not hits else "varias coinciden, sé más concreto:\n  " + "\n  ".join(hits))
        return 1
    app = hits[0]
    if remove:
        ids.remove(app)
        print(f"quitada: {app}")
    elif app in ids:
        print(f"ya estaba fijada: {app}")
    else:
        ids.append(app)
        print(f"fijada: {app}")
    save(ids)
    regenerate()
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
