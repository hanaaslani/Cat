# Whisker Home

A cozy virtual cat care game for Android, made with [Godot 4](https://godotengine.org).

## Get the game on your phone

Every push to `main` builds an Android APK automatically
(see the **Actions** tab, workflow "Build Android APK").
Download the `whisker-home-apk` artifact from the latest run and install it on your phone.

## Open the project on a computer (optional)

1. Install Godot 4.7 (standard version, not .NET) from https://godotengine.org/download
2. In Godot, choose **Import** and pick the `project.godot` file in this folder.
3. Press **F5** (or the ▶ button) to run the game.

## Project layout

- `scenes/` scenes (screens) of the game
- `scripts/` GDScript code
- `assets/` art (SVG for now)
- `.ci/debug.keystore` development-only signing key, so new builds install over old ones.
  A separate release key will be used for the Play Store.
