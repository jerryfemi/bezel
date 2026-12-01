# Bezel landing page

The page at `/`, built with [Jaspr](https://jaspr.site) as a static site.
The studio (the Flutter app in the folder above) is served at `/app/`.

## Work on it

```
dart pub global activate jaspr_cli   # once
cd landing
dart pub get
jaspr serve                           # http://localhost:8080
```

`jaspr serve` shows the page on its own. The live phone in "Make it move"
needs the studio's 3D files at `/app/`, so locally it stays a picture; it
turns live on the built site.

## Files

- `lib/main.server.dart`: the document (title, fonts, styles, script).
- `lib/app.dart`: the page, top to bottom.
- `lib/sections/`: hero, motion, features, closing, icons.
- `web/styles.css`: all styling.
- `web/js/live_phone.js`: the draggable 3D phone (loads when scrolled to).
- `web/images/`: device renders made with `tool/render_shots`.

## Build the whole site

From the project root: `powershell -File tool/build_site.ps1`.
It writes `build/site` (landing at `/`, studio at `/app/`). Deploying is separate.
