# Project Venture — iOS build & signing (from Windows)

You develop on Windows and own an iPhone 16e. Apple requires every iOS app
to be compiled and signed with Xcode on macOS. There is no legal Windows-only
route to a signed IPA. Your three real options:

## Option A — Free, fastest test on your own iPhone (7-day installs)
1. Rent/borrow any Mac for ~1 hour (see Option C), or use a friend's Mac.
2. Install Xcode (free, Mac App Store) and Godot 4.3 (godotengine.org).
3. Open this project in Godot → Project → Install Android/iOS export templates
   (Editor → Manage Export Templates → Download).
4. Project → Export → iOS. Set your Apple ID team in the preset
   (`application/app_store_team_id` = your Team ID from developer.apple.com).
   A free Apple ID works: Xcode creates a personal provisioning profile.
5. Export creates an Xcode project. Open it in Xcode, plug in your iPhone 16e,
   select it as the run destination, press ▶ Run.
6. On the iPhone: Settings → General → VPN & Device Management → trust your
   developer certificate. The game installs and plays offline.
   Free-team installs expire after 7 days; re-run from Xcode to renew.

## Option B — Apple Developer Program ($99/year) — for TestFlight/App Store
Same steps, but enrol at developer.apple.com with your Apple ID first.
You then get 1-year provisioning, TestFlight distribution to testers,
and App Store submission. Bundle ID is preset to
`com.kynn.projectventure` — change it if you register a different one.

## Option C — No Mac at home: remote Mac / CI
- Mac rental by the hour/day: MacinCloud, Scaleway Mac mini, AWS EC2 Mac.
- CI that builds iOS from a git push: Codemagic, GitHub Actions macOS runners,
  Xcode Cloud. These still need your Apple signing certificates/profiles
  uploaded to them — nobody can sign as you without your Apple account.

## What I cannot do for you
Sign an IPA in this workspace: I have no macOS, no Xcode, and no access to
your Apple signing identity (and you should never share that password).
Anyone offering a "signed IPA" without your Apple account is either using
their own certificate (revocable, against Apple rules) or malware.

## Performance targets already set in the project
- Mobile renderer, 0.85 render scale (adjustable in Settings), MSAA 2x.
- ETC2/ASTC texture compression for iPhone GPUs.
- Minimum iOS 13 in the preset (iPhone 11 and 16e both far exceed this).
- Shadows toggle + render-scale toggle in the in-game Settings for older phones.
