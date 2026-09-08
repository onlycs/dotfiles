#!/usr/bin/env python3

import argparse
import colorsys
import json
import sys
from pathlib import Path

from jinja2 import Environment, StrictUndefined, TemplateError


def hex_to_hls(hex_color):
    h = hex_color.lstrip("#")
    r, g, b = (int(h[i : i + 2], 16) / 255 for i in (0, 2, 4))
    return colorsys.rgb_to_hls(r, g, b)


def hls_to_hex(h, l, s):
    r, g, b = colorsys.hls_to_rgb(h % 1.0, l, s)
    return "#%02x%02x%02x" % (round(r * 255), round(g * 255), round(b * 255))


def filter_hue(color, degrees):
    """Set the hue to an absolute value (0-360deg), keeping the source
    color's saturation/lightness. This is a *replace*, not a relative
    rotation -- degrees line up with standard HSL hue positions
    (0=red, 30=orange, 60=yellow, 120=green, 180=cyan, 240=blue,
    270=purple, 320=magenta)."""
    _, l, s = hex_to_hls(color)
    return hls_to_hex(degrees / 360, l, s)


def filter_rgb(color):
    h = color.lstrip("#")
    return ",".join(str(int(h[i : i + 2], 16)) for i in (0, 2, 4))


def filter_alpha(color, amount):
    byte = max(0, min(255, round(float(amount) * 255)))
    return "#%02x" % byte + color.lstrip("#")


def filter_strip(color):
    """Strip the leading '#' from a hex color, e.g. for formats like
    Hyprland's rgb(RRGGBB) that don't use it."""
    return color.lstrip("#")


def resolve_role(matugen_data, role, mode):
    """Resolve colors.<role>.<mode>.color, falling back to default/dark/light."""
    try:
        block = matugen_data["colors"][role]
    except KeyError:
        return None
    for key in (mode, "default", "dark", "light"):
        if key in block and "color" in block[key]:
            return block[key]["color"]
    return None


def build_context(matugen_data, mode, image):
    context = {"mode": mode}
    if image is not None:
        context["wallpaper"] = image
    for role in matugen_data.get("colors", {}):
        value = resolve_role(matugen_data, role, mode)
        if value is not None:
            context[role] = value
    return context


def main():
    parser = argparse.ArgumentParser(
        description="Render a text template against a matugen colors.json (Jinja2, with hue/alpha filters)."
    )
    parser.add_argument("colors", type=Path, help="Path to matugen colors.json")
    parser.add_argument("template", type=Path, help="Path to the template file")
    parser.add_argument("image", type=Path, help="Path to image")
    parser.add_argument(
        "output", type=Path, help="Path to write the rendered output to"
    )
    args = parser.parse_args()

    try:
        matugen_data = json.loads(args.colors.read_text())
    except FileNotFoundError:
        sys.exit(f"error: '{args.colors}' not found")
    except json.JSONDecodeError as e:
        sys.exit(f"error: '{args.colors}' is not valid JSON ({e})")

    try:
        template_text = args.template.read_text()
    except FileNotFoundError:
        sys.exit(f"error: '{args.template}' not found")

    mode = matugen_data.get("mode") or "dark"

    env = Environment(undefined=StrictUndefined)
    env.filters["hue"] = filter_hue
    env.filters["alpha"] = filter_alpha
    env.filters["strip"] = filter_strip
    env.filters["rgb"] = filter_rgb

    try:
        template = env.from_string(template_text)
        output = template.render(**build_context(matugen_data, mode, args.image))
    except TemplateError as e:
        sys.exit(f"error rendering template: {e}")

    args.output.write_text(output)
    print(f"wrote {args.output} (mode: {mode})")


if __name__ == "__main__":
    main()
