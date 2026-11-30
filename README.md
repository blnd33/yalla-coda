# Yalla Coda

**English** · [العربية](README.ar.md)

A simple Ludo-style board game for Android and iOS (Flutter), with a plain-PHP + MySQL
backend and a live admin control panel. Yalla Coda has its own name, colours, logo,
characters and art. Only the public-domain Ludo rules are reused.

---

## 🚀 Testers: one double-click (Windows)

You don't need Flutter, Android or any coding tools. A ready-built copy of the game is
in the `play/` folder.

1. Install **XAMPP** from <https://www.apachefriends.org/> (keep the default folder
   `C:\xampp`).
2. Download this project: on GitHub click the green **Code** button → **Download ZIP**,
   then unzip it. (Or `git clone https://github.com/blnd33/yalla-coda.git`.)
3. Double-click **`START-TEST.bat`** in the project folder.
4. Open **[TEST-REPORT.md](TEST-REPORT.md)** (Arabic:
   [TEST-REPORT.ar.md](TEST-REPORT.ar.md)), go through the tests, fill in the results
   and send the file back.

`START-TEST.bat` does everything for you:

* finds XAMPP and starts **MySQL** if it isn't running;
* creates the `yalla_coda` database (safe to run again: existing players are kept);
* starts the server in a window called **"Yalla Coda server"** (keep it open; close it
  to stop);
* opens the game at <http://127.0.0.1:8090/play/> and the admin panel at
  <http://127.0.0.1:8090/backend/admin/> (user **`admin`**, password **`admin123`**).

If something goes wrong it shows a red **[X]** line explaining what to do. Common cases:

| Message | What to do |
|---|---|
| Windows says **"Windows protected your PC"** or asks if you want to run the file | That's normal for a file from a downloaded ZIP. Click **More info → Run anyway** (or **Run**). |
| `XAMPP was not found` | Install XAMPP. If it's not in `C:\`, `D:\` or `E:\xampp`, open `START-TEST.bat` in Notepad and put your XAMPP folder on the line `set "XAMPP="`. |
| `MySQL did not start` | Open the XAMPP Control Panel, click **Start** next to MySQL, then run `START-TEST.bat` again. |
| `Could not create the database` | Your MySQL `root` user has a password. Put it in `backend\config\db.php` (`DB_PASS`) and import `backend\schema.sql` from phpMyAdmin. |
| The game page stays blank | Use a current Chrome or Edge, and make sure the "Yalla Coda server" window is still open. |

---

## 🛠 Developers: run from source in the browser (Windows)

Use this when you change the Flutter code. It runs the game with Flutter instead of the
ready-built `play/` copy. It takes about 10 minutes the first time.

### 1. Install these once

| Tool | Notes |
|---|---|
| [XAMPP](https://www.apachefriends.org/) | Only **MySQL** and **PHP** are used here. |
| [Flutter](https://docs.flutter.dev/get-started/install/windows) **3.47 or newer** | Check with `flutter --version`. Older versions fail with `material_ui not found`. |
| [Git](https://git-scm.com/) | To download the project. |
| Google Chrome or Microsoft Edge | The game runs in it. |

### 2. Download the project

```powershell
git clone https://github.com/blnd33/yalla-coda.git
cd yalla-coda
```

### 3. Create the database

Open the **XAMPP Control Panel** and click **Start** next to **MySQL**. Then, in the
`yalla-coda` folder:

```powershell
cmd /c "C:\xampp\mysql\bin\mysql.exe -u root < backend\schema.sql"
```

This creates the `yalla_coda` database and the default admin account. (You can also
import `backend\schema.sql` from phpMyAdmin instead; see section 2.)

### 4. Start the backend (keep this window open)

In the `yalla-coda` folder:

```powershell
C:\xampp\php\php.exe -S 127.0.0.1:8090 -t .
```

Check it: open <http://127.0.0.1:8090/backend/api/profile.php>. You should see
`{"ok":false,"error":"Missing auth token"}`. That means PHP and the database work.

### 5. Start the game (in a second window)

```powershell
cd yalla-coda\flutter_app
```

```powershell
flutter pub get
```

```powershell
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8090/backend
```

Chrome opens with the game. The first start takes a minute or two. The login screen
shows `Server: http://127.0.0.1:8090/backend` at the bottom. Use `-d edge` for Edge.

### 6. Open the admin panel

<http://127.0.0.1:8090/backend/admin/>. Log in with **`admin` / `admin123`**.

### 7. What to test

Use the checklist in [TEST-REPORT.md](TEST-REPORT.md). To stop, press **Ctrl+C** in
both windows.

> The PHP built-in server above is for local testing only. It ignores the `.htaccess`
> files, so never expose it to a network. For the full Apache setup and for phones, see
> the sections below.

### Updating the ready-built game in `play/`

`play/` is a release build of `flutter_app`. After changing the Flutter code, rebuild
it so testers get the new version (run in `flutter_app`, in PowerShell):

```powershell
flutter build web --release --base-href /play/ --no-web-resources-cdn --no-source-maps --dart-define=API_BASE_URL=http://127.0.0.1:8090/backend
```

Then replace the contents of `play/` with `flutter_app\build\web`, leaving out the
`*.symbols` files, `flutter.js.map`, `.last_build_id` and the unused `canvaskit\skwasm*`,
`canvaskit\wimp*` and `canvaskit\webparagraph` files, and commit.

---

## Project layout

```
yalla-coda/
├── START-TEST.bat           double-click to test (needs only XAMPP)
├── TEST-REPORT.md           test checklist to fill in (Arabic: TEST-REPORT.ar.md)
├── play/                    ready-built web version of the game (no Flutter needed)
├── backend/                 → copy to C:\xampp\htdocs\yalla-coda\backend
│   ├── schema.sql           → import in phpMyAdmin (creates DB `yalla_coda`)
│   ├── config/
│   │   ├── db.php           PDO connection, JSON helpers, level curve, limits
│   │   ├── cors.php         permissive CORS + OPTIONS preflight (game API only)
│   │   └── auth.php         bearer-token helpers
│   ├── api/                 game API (JSON)
│   │   ├── register.php     POST username, email?, password
│   │   ├── login.php        POST username (or email), password
│   │   ├── profile.php      GET  (Bearer token) – live from DB
│   │   ├── game_result.php  POST won, stake (Bearer token)
│   │   └── avatar.php       POST avatar (Bearer token) – choose your character
│   └── admin/               admin control panel
│       ├── index.php        login (session)
│       ├── dashboard.php    live player table, refreshes every 3 s
│       ├── users.php        GET  ?q= search      (JSON)
│       ├── update_user.php  POST id, field, value (JSON)
│       ├── grant.php        POST id, currency, amount (JSON, atomic)
│       ├── log.php          GET  recent admin actions (JSON)
│       └── logout.php
└── flutter_app/             Flutter project (Android + iOS + web)
    ├── assets/fonts/        Fredoka font (SIL Open Font License, OFL.txt)
    ├── web/                 web shell, so the game also runs in a browser
    └── lib/
        ├── config.dart              ← API base URL lives here
        ├── theme.dart               colours, typography, page transitions
        ├── characters/              the Coda Crew (drawn in code, no images)
        │   ├── crew.dart            names, colours, taglines
        │   ├── character_painter.dart
        │   └── character_view.dart  blinking / bobbing / cheering widget
        ├── services/api_service.dart
        ├── services/payment_service.dart  (TODO stubs only)
        ├── game/ludo_game.dart      pure Ludo rules (unit-tested)
        ├── game/board_geometry.dart
        ├── widgets/                 board, 3D dice, toy buttons, background, effects
        └── screens/                 intro, login, register, home, crew, ludo, shop
```

---

## 1. Requirements

| Tool | Version |
|---|---|
| XAMPP (Apache + MySQL/MariaDB + PHP) | PHP **8.0+** (XAMPP's current PHP 8.2 is fine) |
| Flutter | **3.47 or newer** (built and tested with 3.50.1 stable) |
| Android Studio (emulator/SDK) and/or Xcode (iOS, macOS only) | current |
| JDK (for Android builds) | **17 or newer** (Android Studio ships one) |
| Free disk space | about **10 GB** for an Android build + emulator (see below) |

> **Android: what the first build downloads.** The first `flutter run` / `flutter build apk`
> downloads Gradle, the Android Gradle plugin, **Android SDK Build-Tools 36.0.0** and the
> **Android NDK 28.2.13676358** (about 3 GB in total). An Android 36 emulator also needs
> about **7.3 GB** free on the drive that holds its AVD folder. Install the SDK
> **command-line tools** (Android Studio → SDK Manager → SDK Tools) so these downloads
> can install themselves, and run `flutter doctor --android-licenses` once.

> **Why Flutter 3.47+?** Newer Flutter versions moved Material widgets into the
> `material_ui` package, and `package:flutter/material.dart` is now deprecated, so the
> app imports `package:material_ui/material_ui.dart`. On an older Flutter, remove the
> `material_ui` line from `pubspec.yaml` and replace every
> `import 'package:material_ui/material_ui.dart';` with
> `import 'package:flutter/material.dart';`.

---

## 2. Database: import `schema.sql`

1. Start **Apache** and **MySQL** in the XAMPP Control Panel.
2. Open <http://localhost/phpmyadmin>.
3. Click the **Import** tab, choose `backend/schema.sql`, then click **Go**.
   The file creates the `yalla_coda` database, the `users`, `admins` and `admin_log`
   tables, and the default admin account.

The DB connection is set in `backend/config/db.php`. It uses the XAMPP defaults:
host `127.0.0.1`, user `root`, empty password.

---

## 3. Backend: put it under `htdocs`

Copy the **`backend`** folder so the path is:

```
C:\xampp\htdocs\yalla-coda\backend\api\login.php
C:\xampp\htdocs\yalla-coda\backend\admin\index.php
...
```

Quick test in a browser: <http://localhost/yalla-coda/backend/api/profile.php> should
return `{"ok":false,"error":"Missing auth token"}`. That JSON means PHP and the DB
are working.

---

## 4. Admin panel

* URL: **<http://localhost/yalla-coda/backend/admin/>**
* Default login: **`admin` / `admin123`**. Change it before the panel is reachable from
  any network (see "Changing the admin password" below).

The dashboard lists every player and refreshes every 3 seconds, so a new registration
appears right away. Each row has these controls:

| Column | Controls |
|---|---|
| Player | character picker (emoji + crew name), ✎ rename, id, character name and email |
| Coins | editable field + **Set** (absolute value), **+10k**, **+1M**, **MAX** (999,999,999) |
| Gems | editable field + **Set**, **+500**, **+100k**, **MAX** |
| Level / XP | editable level + **Set**, XP progress |
| Wins | won / played, win rate |
| Status | **Ban** / **Unban** |

* While you type in a field, the auto-refresh leaves that field alone. Edited but unsaved
  fields get a yellow border. Press **Enter** to save or **Esc** to revert.
* Every change is written to `admin_log` and shown in the **Recent admin activity** panel.
* All admin endpoints require the admin session. POSTs also need a CSRF token, which the
  dashboard sends for you.

**How changes reach the game:** the app calls `profile.php` every 3 seconds, and that
endpoint reads the database live. A grant, level change or ban made in the panel shows
up in the app within about 3 seconds, with a small notice. A banned player sees an
"Account suspended" card and can't start matches or log in again.

### Changing the admin password

```bash
C:\xampp\php\php.exe -r "echo password_hash('YourNewStrongPassword', PASSWORD_DEFAULT);"
```

Copy the printed hash. In phpMyAdmin, open `yalla_coda` → `admins` → edit the `admin`
row and paste the hash into `password_hash`.

---

## 5. Flutter app: point it at the backend

The URL is set in **`flutter_app/lib/config.dart`**:

```dart
static const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://10.0.2.2/yalla-coda/backend',
);
```

| Where the app runs | Base URL |
|---|---|
| Android emulator | `http://10.0.2.2/yalla-coda/backend` (default; `10.0.2.2` = your PC) |
| iOS simulator | `http://localhost/yalla-coda/backend` |
| Real phone | `http://<PC-LAN-IP>/yalla-coda/backend`, e.g. `http://192.168.1.50/yalla-coda/backend` |

For a real phone:
* Find the PC's IP with `ipconfig` (IPv4 Address of your Wi-Fi/Ethernet adapter).
* The phone must be on the same Wi-Fi network.
* Windows Firewall must allow **Apache HTTP Server (httpd.exe)** on *Private* networks.

You can change the URL without editing code:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.50/yalla-coda/backend
```

Plain `http://` is already allowed for development: `usesCleartextTraffic` is set in
the Android manifest, and an App Transport Security exception is in the iOS
`Info.plist`. Remove both and use HTTPS before you release the app.

### Run it

```bash
cd flutter_app
```

```bash
flutter pub get
```

```bash
flutter run
```

Run the rules tests:

```bash
flutter test
```

### Run it in a browser

The `web/` folder is included, so the game also runs in Chrome or Edge with no emulator.
With the Apache setup from section 3, the browser runs on your PC, so use `localhost`:

```bash
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost/yalla-coda/backend
```

If you use the PHP built-in server from the **Quick start** instead, the URL is
`http://127.0.0.1:8090/backend` in a browser and `http://10.0.2.2:8090/backend` in the
Android emulator.

---

## 6. Look & feel

**Design.** The palette is a dark "candy night" background with four bright team
colours: aqua, violet, coral and sunny yellow. Text uses the rounded **Fredoka** font,
which ships in `assets/fonts`. Buttons are chunky 3D "toy" buttons that press down when
tapped, and the main PLAY button has a moving shine. Panels are frosted glass. Behind
every screen, dice, stars and pawns drift slowly.

**The Coda Crew.** Eight original characters. They're drawn in code, so there are no
image files to manage, and they stay sharp at any size.

| Key | Name | Tagline |
|---|---|---|
| fox | **Zippy** | Quick paws, quicker rolls. |
| owl | **Prof. Hoot** | Has calculated every move. |
| cat | **Mochi** | Always lands on safe squares. |
| panda | **Bamboo** | Chill, cuddly, unbeatable. |
| lion | **Sol** | Rules the board with a roar (and a tiny crown). |
| frog | **Hopper** | Hops six squares in one leap. |
| robot | **Bolt** | Computes the perfect roll. |
| alien | **Zorp** | Came for the dice, stayed for the coins. |

They blink, glance around and bob while idle. They jump for joy when you win or get a
grant, and sulk when you lose. You pick one when you register, and you can change it
anytime from **Crew** on the home screen. The keys are the same `avatar` values the
backend and admin panel use. On the board, every player's pieces are their character,
painted in their team colour. Computer opponents are crew members too (Bolt, Prof. Hoot,
Sol, ...), never the same character as you.

**Animations**
* **Intro:** the crew drops onto a stage one by one with a bounce, the logo spins in
  over a rotating sunburst, the title pops and a loading bar fills. Then everyone cheers
  and the app fades in. It lasts about 3.5 s; tap to skip.
* **Screens:** elements slide in one after another, pages fade and zoom between
  screens, and coin, gem and XP numbers count up when they change.
* **Board:** pieces hop square by square in an arc. A captured piece flies home with a
  "poof". The pieces you can move bounce with a pulsing ring. The die tumbles, then
  lands with a bounce.
* **End of match:** a victory screen with confetti and your character celebrating, or a
  "So close!" screen with the winner cheering.

---

## 7. The game

* You play against 1–3 computer players on one device. Before each match you pick the
  number of players (2–4), tokens per player (2–4) and a coin stake.
* Rules: roll a 6 to leave the yard. A 6, a capture or bringing a token home gives a
  bonus roll (three 6s in a row ends the turn). Star squares and start squares are safe.
  You need the exact roll to reach home. The first player to bring all tokens home wins.
* When you have more than one possible move, the pieces you can move bounce; tap one.
* When the match ends, the app calls `game_result.php`:
  * Win: +stake coins and +50 XP.
  * Loss: −stake coins and +15 XP.
  * Level curve: total XP for level *L* = 100 × (L−1)², so L2 = 100, L3 = 400,
    L4 = 900 and so on. A level you set in the admin panel is never lowered by this
    curve.
* Leaving a match early asks for confirmation and counts as a loss.

> Because the match runs on the phone, the server trusts the reported win or loss. That
> is fine for a single-device game. A real online mode would need the server to run the
> match.

---

## 8. Payments (not implemented, on purpose)

The **Shop** screen has **App Store / Play** and **Pay with FIB** buttons for each pack.
They are clearly marked TODO stubs in `lib/services/payment_service.dart`. Tapping one
shows "Coming soon". Nothing in the app credits coins or gems. A real implementation
must work like this:

1. **App Store / Google Play:** buy with the official `in_app_purchase` plugin, then
   send the receipt or purchase token to a new backend endpoint. That endpoint verifies
   it with Apple's or Google's server APIs, stores the transaction ID to block replays,
   and only then credits the user.
2. **FIB:** the backend creates the payment with FIB using its secret credentials. The
   app opens the FIB deep link. The backend credits the user only after FIB reports the
   payment as paid, through its callback or status API.

Until then, grant coins and gems to your own test accounts from the admin panel.

---

## 9. API reference

All responses are JSON: `{"ok":true,...}` or `{"ok":false,"error":"..."}`. Request
bodies can be JSON or form-encoded. Responses never include `password_hash` or
`auth_token`. The DB stores only a SHA-256 hash of each token.

| Endpoint | Auth | Input | Returns |
|---|---|---|---|
| `POST api/register.php` | – | `username` (3–20, `A-Z a-z 0-9 _`), `email` (optional), `password` (6–72), `avatar` (optional character key; random if missing) | `token`, `user` (1000 coins, 50 gems) |
| `POST api/login.php` | – | `username` (or email), `password` | new `token` (the old one stops working), `user` |
| `GET api/profile.php` | Bearer | – | `user` (live from DB) |
| `POST api/game_result.php` | Bearer | `won` (bool), `stake` (1 … balance) | `result`, `user` |
| `POST api/avatar.php` | Bearer | `avatar`: `fox` `owl` `cat` `panda` `lion` `frog` `robot` `alien` | `user` |

The `user` object contains `id, username, email, avatar, coins, gems, level, xp,
xp_next_level, games_played, games_won, status, created_at, updated_at`.

---

## 10. Troubleshooting

| Symptom | Fix |
|---|---|
| App says "Cannot reach the server" | Wrong base URL; Apache not running; on a real phone, check the LAN IP, Wi-Fi and firewall. Open the URL in the phone's browser to test. |
| `Missing auth token` even when logged in | Apache is dropping the `Authorization` header. `backend/api/.htaccess` fixes this when `AllowOverride` is enabled (it is by default in XAMPP). The server also accepts an `X-Auth-Token` header as a fallback. |
| "Database connection failed" | MySQL isn't started, `schema.sql` wasn't imported, or the credentials in `config/db.php` are wrong. |
| Admin panel keeps sending you back to login | Cookies are blocked for localhost, or PHP can't write sessions (check `session.save_path` in `C:\xampp\php\php.ini`). |
| Flutter build: `material_ui` not found | Your Flutter is older than 3.47. See section 1. |
| Gradle: `Failed to install the following SDK components` (NDK or Build-Tools) | The SDK can't install packages by itself. Install the SDK command-line tools, accept licenses with `flutter doctor --android-licenses`, and check there is enough free disk space. You can also install the named NDK / Build-Tools version from Android Studio → SDK Manager. |
| Emulator: `Not enough space to create userdata partition` | The drive with the AVD folder needs about 7.3 GB free. Free up space, or move the AVD folder to another drive and set the `ANDROID_AVD_HOME` environment variable to it. |
| Emulator screen stays black | A brand-new emulator's first (cold) boot takes 2–5 minutes. Wait until `adb shell getprop sys.boot_completed` prints `1`. |

### Known issue

* **Android debug build:** right after logging in by typing on the on-screen keyboard,
  a red error screen can appear (`'_dependents.isEmpty': is not true`). The login itself
  succeeds; reopening the app shows the home screen. It doesn't happen in the browser
  version. Not fixed yet.

---

## ✅ First-run checklist

1. ☐ Install XAMPP, then start **Apache** and **MySQL**.
2. ☐ Copy `backend/` to `C:\xampp\htdocs\yalla-coda\backend\`.
3. ☐ phpMyAdmin → **Import** → `backend/schema.sql` → **Go**.
4. ☐ Open <http://localhost/yalla-coda/backend/api/profile.php>. You should see `{"ok":false,"error":"Missing auth token"}`.
5. ☐ Open <http://localhost/yalla-coda/backend/admin/> and log in with `admin` / `admin123`. Change this password soon.
6. ☐ If you use a real phone, set `apiBaseUrl` in `flutter_app/lib/config.dart` (the emulator default needs no change).
7. ☐ `cd flutter_app` → `flutter pub get` → `flutter run`.
8. ☐ Watch the intro, then register a player and pick a character. The player appears in the dashboard within 3 seconds.
9. ☐ Click **+1M** coins for that player. Within about 3 seconds the app shows the new balance and an "Account updated" notice.
10. ☐ Play a match, then watch games played, wins and coins update in the dashboard.
