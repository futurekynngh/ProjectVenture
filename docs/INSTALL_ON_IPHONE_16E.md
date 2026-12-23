# Install Project Venture on your iPhone 16e — step by step

Simple truth first: Apple only lets a Mac (Xcode) build/sign iPhone apps.
You are on Windows, so pick ONE of these 3 routes:

## ROUTE 1 — You can touch a real Mac (friend, school, office, café) — FREE
Best first test. The app runs 7 days, then re-run to renew (free Apple ID rule).
1. On your Windows PC: download ProjectVenture_Source_v0.1.zip, unzip it.
   Copy the ProjectVenture folder to a USB drive / Google Drive.
2. On the Mac: install Xcode (free, Mac App Store — big download, ~1 hour)
   and Godot 4.3 from godotengine.org (free).
3. Open Xcode once, agree to the licence, let it install components.
   Xcode → Settings → Accounts → + → sign in with YOUR Apple ID (the one on
   your iPhone). Never share this password with anyone, including me.
4. Open Godot → Import → choose ProjectVenture/project.godot → Import & Edit.
5. Editor → Manage Export Templates → Download and Install.
6. Project → Export → iOS preset is already made. Fill in:
   - App Store Team ID: your 10-character code. Find it at
     developer.apple.com → Account (next to your name), or in Xcode
     Signing & Capabilities after step 8. (Free accounts: Xcode shows a
     "Personal Team" — use its Team ID.)
   - Bundle Identifier: keep com.kynn.projectventure (must be unique;
     if Apple says taken, change to com.kynn.projectventure1).
7. Click Export Project → choose an empty folder → name it ProjectVenture.
   Godot creates an Xcode project there.
8. Open that folder's .xcodeproj in Xcode. Plug your iPhone 16e into the Mac
   with a cable. Unlock the phone, tap Trust if asked.
9. In Xcode top bar, select your iPhone as the run destination.
   Select the project → Signing & Capabilities → tick
   "Automatically manage signing" → Team: your Personal Team.
10. Press ▶ Run. First build takes a few minutes.
11. On the iPhone, if it says "Untrusted Developer":
    Settings → General → VPN & Device Management → tap your Apple ID →
    Trust. Then open Project Venture from your home screen. 🎮
12. After 7 days the app stops opening (free signing expiry). Plug into the
    Mac and press ▶ Run again to renew. Your save game stays on the phone.

## ROUTE 2 — No Mac at all, cheapest = FREE — GitHub builds it, AltStore installs it
A ready-made GitHub Actions workflow is included (.github/workflows/build-ios.yml):
GitHub's free macOS runner exports the Godot project, builds with Xcode
signing OFF, and gives you ProjectVenture-unsigned.ipa to download.
AltStore on Windows then signs it with your free Apple ID (7-day expiry,
max 3 sideloaded apps). Full clicks are in the chat guide; fallback if
GitHub Actions is unavailable: rent a cloud Mac for a day as below.
1. Rent a cloud Mac by the day (e.g. MacinCloud pay-as-you-go, about
   $4–5/day as checked Dec 2026; prices change, confirm before paying).
   You connect from Windows with Remote Desktop. Xcode is pre-installed.
2. Upload the ProjectVenture folder to that Mac, do steps 4–7 above.
3. In Xcode: Product → Archive is blocked for free accounts, so instead
   build for a generic iOS device and export the .app, zip it as
   ProjectVenture.ipa (Payload folder method), download it to Windows.
   (If this step fights you, Route 3 removes it entirely.)
4. On Windows install AltStore/AltServer from altstore.io (official site
   only), connect iPhone by cable/Wi-Fi, and sideload the .ipa signing in
   with your free Apple ID inside AltServer.
5. Trust the developer profile on the phone (Route 1 step 11).
   Refresh every 7 days from AltStore while phone + PC share Wi-Fi.

## ROUTE 3 — No Mac, proper way — Apple Developer Program + TestFlight ($99/yr)
Best if you will publish. No cables, no 7-day expiry, testers included.
1. Enrol at developer.apple.com ($99/year, your Apple ID + 2FA).
2. Rent a cloud Mac for a day (Route 2 step 1) or use CI (Codemagic /
   Xcode Cloud). Do steps 4–7 with your real Team ID.
3. In Xcode: Product → Archive → Distribute App → App Store Connect → Upload.
4. At appstoreconnect.apple.com create the app record (bundle ID
   com.kynn.projectventure), open TestFlight, add yourself as tester.
5. Install TestFlight on your iPhone 16e, accept the invite, install
   Project Venture. Builds last 90 days; upload a new one to renew.
6. Same route later submits to the App Store when the game is finished.

## Troubleshooting
- "Team ID required / JSON error" in Godot export → Team ID is wrong;
  it is 10 characters, not your name.
- "Bundle ID not available" → change the last part, keep it unique.
- Signing errors in Xcode → Signing & Capabilities → Automatically manage
  signing ON, correct Team, unique bundle ID. 90% of errors are these three.
- App opens then closes after a week → free signing expired; renew (Route 1
  step 12) or move to Route 3.
- Slow on iPhone 11 → in-game Settings: Shadows OFF, Graphics Balanced.
