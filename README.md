# PROJECT VENTURE — v0.1 playable vertical slice

Godot 4.3 project. Open `project.godot` in Godot (Windows/Mac/Linux) and press ▶.

## What is real and working in this build
- Third-person character: walk, run, turn, procedural limb-swing animation,
  touch joystick + drag camera (WASD / right-mouse drag / E on desktop).
- Accra-inspired city (Osu/Oxford Street): roads with markings, pavements,
  ~40 buildings with lit windows, plaza fountain, trees, lamps, street-vendor
  stalls, hero locations — Venture Fashion, Osu Market, Accra Bank,
  Your Business HQ, Café Aroma, Supermarket.
- 18 pedestrians (6 behave as customers who drift to your HQ), 8 traffic cars.
- Fashion showroom interior: enter/exit, clothing racks, full-length mirror,
  mannequin wearing your outfit, buy & wear tops/trousers/shoes (visible on
  the character instantly), skin tone + hairstyle customisation, favourites.
- Business simulation in GH₵: name & register a company (GH₵ 1,500 setup),
  3 suppliers with cost/quality trade-offs, buy inventory, set price,
  advertise, hire employees, upgrade quality, daily accounts — rent,
  electricity, salaries, revenue, profit/loss, lifetime totals.
- Customer simulation: daily demand from reputation, quality, marketing,
  staff capacity and price elasticity; stock-outs and overpricing damage
  reputation; fair pricing grows it.
- Three modes: Entrepreneur (GH₵ 5,000), Business Owner (inherit Osu Style
  Hub), Creative (GH₵ 100,000, no fixed costs).
- Local JSON save/load (cash, day, outfit, owned clothes, favourites,
  business, employees, inventory, reputation, position, settings);
  auto-saves on pause/close and after every major action.
- Original synthesized audio: footsteps synced to stride, doors, cash
  register, success/error, UI clicks, looping highlife-inspired music and
  city ambience. Volume + shadows + render-scale settings.
- App icon, iOS + Web export presets, landscape, offline single-player.

## Honest limitations of v0.1 (not faked, not hidden)
- Art is clean stylised procedural 3D, NOT photorealistic. Realistic humans
  need licensed scanned characters (e.g. Character Creator / DAZ with game
  licences), mocap animation and texture artists — a budget item, listed in
  docs/ROADMAP_TO_REALISTIC.md. The gameplay systems do not change when
  those assets replace the procedural ones.
- No signed IPA is included: Apple signing requires macOS + Xcode + your
  Apple identity. Exact steps: docs/IOS_BUILD_AND_SIGNING.md.
- Sitting, door-opening animation, vehicle driving, interiors for every
  building, and product-development minigames are roadmap items, not in v0.1.

## Controls
Left thumb / WASD move • drag right side / right-mouse camera •
INTERACT button / E • RUN button / Shift • BUSINESS / B • MAP / M • Esc menu.

<!-- build trigger -->

<!-- build retry 2 -->
