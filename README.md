# PRYZEN: DHAKA CITY — Offline Android Open-World Game

An original third-person 3D open-world city game for Android, built with Godot 4 and designed to run offline.

## Creative direction
A modern fictionalized Dhaka-inspired city with selected recognizable local environments: Buriganga riverfront and Sadarghat-inspired terminal, Old Dhaka bazaar lanes, a Hatirjheel-inspired lake and bridge, and a modern glass-tower district. Future milestones will add recognizable original interpretations of Lalbagh Fort, Ahsan Manzil, the National Parliament complex and Shaheed Minar.

The game takes broad genre inspiration from open-world city action games (free roaming, third-person camera, vehicles, missions and city activities). It does not copy Gangstar Mirage City's code, maps, characters, art, branding, audio or other proprietary assets.

## Current foundation
- Procedurally generated modern city grid and building blocks
- Dhaka-inspired riverfront, bazaar, lake/bridge and business district
- Third-person character controller and follow camera
- Basic Android touch controls and offline-first architecture
- Android export preset and GitHub Actions APK build workflow

## Build
1. Install Godot 4.3 Standard and matching export templates.
2. Open/import `project.godot`.
3. Run the main scene with F6/F5.
4. For Android export, configure Android SDK/JDK and export using the Android preset. GitHub Actions is configured to build a debug APK and publish it as a workflow artifact.

## Controls
- Desktop: WASD move, Shift sprint, Space jump, left mouse drag to look.
- Android: left virtual pad to move, Sprint and Jump buttons, drag right side to look.

## Roadmap
1. Validate the current project and Android build pipeline.
2. Improve Dhaka districts, landmark silhouettes, roads and environmental art.
3. Add vehicles and driving.
4. Add missions, pedestrians, traffic and police gameplay.
5. Add save/load, settings, audio and performance tuning for Redmi Note 14 Pro 5G.
6. Build, install and test APK on a real Android device.

This is an evolving prototype, not yet a finished or device-tested APK.
