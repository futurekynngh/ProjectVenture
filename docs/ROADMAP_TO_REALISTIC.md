# Roadmap: v0.1 → realistic, store-ready Project Venture

## Phase 1 (this build) — systems first ✅
City, character controller, showroom, business/customer simulation, modes,
save, sound, touch UI, iOS export preset. Tested headlessly (see TESTING.md).

## Phase 2 — realistic characters & animation (needs budget/assets)
- Character pipeline: Reallusion Character Creator 4 + iClone, or DAZ 3D with
  interactive licences; export FBX → Godot. Budget roughly $300–$900 in
  licences for a small cast, or hire a character artist.
- Clothing as skinned meshes per outfit (replaces colour-swap), cloth materials.
- Mocap: Rokoko / Move.ai / Mixamo (free starter set) for walk/run/sit/
  interact/door animations with blend trees.
- Face customisation via morph targets (blend shapes) in the showroom UI.

## Phase 3 — city depth
- Interiors for café/supermarket/bank/office, enterable shops, day/night cycle,
  weather, more districts (Airport City, Jamestown, East Legon), trotro traffic,
  NPC schedules and dialogue, quests that teach business concepts.

## Phase 4 — business depth
- Product development (design → prototype → launch), loans & interest,
  multiple businesses/properties, competitor AI shops, events (festivals,
  power cuts, currency swings), staff management, financial reports screen.

## Phase 5 — ship
- Apple Developer Program enrolment, TestFlight beta on iPhone 16e + iPhone 11,
  performance profiling (target 60fps 16e / 30fps 11), App Store listing,
  privacy policy (offline game = simple), age rating, screenshots.

## Why Godot 4
Free/open-source (no revenue share), first-class iOS export, mobile renderer
that holds up on iPhone 11, small install size, and you can edit everything
on your Windows PC — only the final Xcode signing step needs a Mac.
