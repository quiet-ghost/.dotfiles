---
name: favicon-from-svg
description: Replace a website's favicon and app icons from an SVG logo. Use when the user asks to update a favicon, tab icon, or apple-touch-icon, especially with a new logo.
---

# Favicon from an SVG logo

## 1. Inspect first

Find existing icon files and the tags that reference them (often `index.html` or a base layout). Keep the same filenames, sizes, and formats so code changes stay minimal. Check whether the SVG has a large empty margin or fine detail.

## 2. Build the icons

Use ImageMagick (`magick`). Trim empty margin, centre on a square canvas, and render each size separately so small sizes can be sharpened. For a detailed illustration, crop to the recognisable part (e.g. hood/face) rather than shrinking the whole image.

```sh
magick -background none logo.svg -trim +repack -resize 512x512 -gravity center -background none -extent 620x620 /tmp/logo-square.png

for size in 16 32 48 64; do
  magick /tmp/logo-square.png -resize ${size}x${size} -sharpen 0x0.5 /tmp/icon-${size}.png
done
magick /tmp/icon-16.png /tmp/icon-32.png /tmp/icon-48.png /tmp/icon-64.png public/favicon.ico
magick /tmp/logo-square.png -resize 192x192 public/icon-192.png
magick /tmp/logo-square.png -resize 180x180 -background '#191724' -gravity center -extent 180x180 public/apple-touch-icon.png
```

Notes:

- Keep transparency for `.ico` and regular PNG icons unless the project's existing style says otherwise.
- If the crop cuts through artwork, put a dark rounded tile behind it (sample the project's existing tile colour) instead of leaving chopped edges.
- Match the existing Apple touch icon background and padding.
- Do not add a huge SVG favicon unless asked; a multi-hundred-KB SVG is heavy for an icon.

## 3. Cache-bust and verify

Browsers cache favicons aggressively. Add or bump a query string on the icon links, e.g. `/favicon.ico?v=2`, in the HTML. Verify the generated files with `identify` and inspect enlarged 16/32 px renders. Tell the user to hard-refresh; a normal reload may keep the old icon.

Do not commit unless asked.
