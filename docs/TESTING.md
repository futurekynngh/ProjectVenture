# Testing report — Project Venture v0.1 (2026-12-23)

Engine: Godot 4.3.stable (Linux headless + OpenGL capture under Xvfb).
- Project import: clean, no script errors after fixes.
- Automated smoke test (tests/SmokeTest.tscn): 18/18 PASS — modes/capital,
  pedestrian & traffic spawn, interaction zones, fashion purchase + wear,
  business creation, stock purchase, supplier switch, pricing, advertising,
  hiring, quality upgrade, customer day simulation (units sold, accounts),
  owner/creative modes, save/load round-trip.
- Render capture (tests/Capture.tscn): 1280x720 screenshot saved as
  docs/screenshot_city.png; lighting corrected after first capture was
  overexposed (ambient/fog/exposure/saturation adjusted, re-captured).
- NOT tested: real iPhone hardware (no Mac/Xcode/signing identity in this
  workspace), touch feel on device, App Store review. First device test
  must follow docs/IOS_BUILD_AND_SIGNING.md on the iPhone 16e, then iPhone 11
  for the minimum-spec performance pass (shadows/render-scale toggles exist).
