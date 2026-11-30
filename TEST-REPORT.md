# Yalla Coda: test report

**English** · [العربية](TEST-REPORT.ar.md)

Fill this in while you test, then send the file back. For each test, put ✅ (works),
❌ (broken) or ⚠️ (works, but something looks wrong) in the **Result** column. Add what
you saw in **Notes**. Screenshots help a lot.

---

## Before you start

1. Install **XAMPP** from <https://www.apachefriends.org/> (default folder `C:\xampp`).
2. Download the project from <https://github.com/blnd33/yalla-coda>: click the green
   **Code** button, then **Download ZIP**, and unzip it. (Or `git clone` it.)
3. Double-click **`START-TEST.bat`** in the project folder. If Windows says
   "Windows protected your PC", click **More info → Run anyway**.
   It prepares the database, starts the server and opens two browser tabs:
   * the game: <http://127.0.0.1:8090/play/>
   * the admin panel: <http://127.0.0.1:8090/backend/admin/> (user `admin`, password `admin123`)
4. Keep the **"Yalla Coda server"** window open while you test. Close it to stop.

If `START-TEST.bat` shows a red **[X]** message, do what it says. If you're still stuck,
take a screenshot of that window and send it.

**Tip:** put the game and the admin panel side by side, so you can see changes from the
admin panel reach the game (it takes up to 3 seconds).

---

## Your setup

| | |
|---|---|
| Tester name | |
| Date | |
| Windows version | |
| Browser and version | |
| Did START-TEST.bat work first time? | |

---

## Tests

### A. Game: account

| # | Test | Expected | Result | Notes |
|---|---|---|---|---|
| A1 | Open the game | An intro animation plays (characters drop in, logo spins), then the login screen. Tapping skips the intro. | | |
| A2 | **Create an account** with a username, password and a character | You land on the home screen with **1,000 coins** and **50 gems**, level 1. | | |
| A3 | Register with a username that is taken, or a too-short password | A clear error message; no account is created. | | |
| A4 | Log out (top-right button), then log in again | You're back on the home screen with the same coins, gems and character. | | |
| A5 | Log in with a wrong password | A clear error message. | | |
| A6 | Reload the browser page while logged in | You stay logged in. | | |

### B. Game: home, crew and shop

| # | Test | Expected | Result | Notes |
|---|---|---|---|---|
| B1 | Look at the home screen | Your character blinks and moves; coins, gems, level and stats are shown. | | |
| B2 | Tap **Crew** (or **Change**) and pick a different character | The new character is shown on the home screen and kept after logout/login. | | |
| B3 | Tap **Shop** and try the payment buttons | Each shows "Coming soon". No coins or gems are added. (Payments are not built yet.) | | |

### C. Game: playing Ludo

| # | Test | Expected | Result | Notes |
|---|---|---|---|---|
| C1 | Tap **PLAY LUDO** | Match setup: choose players (2–4), pieces (2–4) and a stake. Stakes you can't afford are disabled. | | |
| C2 | Start a match and tap the die | The die rolls; computer players take their turns by themselves. | | |
| C3 | Roll a 6 | You can bring a piece out of the yard and you get another roll. | | |
| C4 | When several moves are possible | The pieces you can move bounce; tapping one moves it square by square. | | |
| C5 | Land on an opponent's piece (not on a star or start square) | It's captured and flies home; you get a bonus roll. | | |
| C6 | Finish a match (win or lose) | A win screen with confetti, or a "So close!" screen. Win: +stake coins and +50 XP. Loss: −stake coins and +15 XP. | | |
| C7 | Back on the home screen | Played, Won and Win rate are updated. | | |
| C8 | Leave a match early (back arrow) | The game asks you to confirm. Leaving counts as a loss. | | |
| C9 | Try 3 and 4 players, and 2 and 3 pieces each | Everything works with each setting. | | |

### D. Admin panel

Log in at <http://127.0.0.1:8090/backend/admin/> with `admin` / `admin123`.

| # | Test | Expected | Result | Notes |
|---|---|---|---|---|
| D1 | Log in with a wrong password | Refused, with an error. | | |
| D2 | Log in with `admin` / `admin123` | The dashboard lists all players and refreshes by itself every 3 seconds. | | |
| D3 | Register a new player in the game | The player appears in the dashboard within about 3 seconds. | | |
| D4 | Search by username, email or `#id` | The list filters correctly. | | |
| D5 | Click **+10k** and **+1M** coins for a player | The balance goes up. The game shows the new balance and an "Account updated" notice within about 3 seconds. | | |
| D6 | Click **+500** and **+100k** gems | Same as D5, for gems. | | |
| D7 | Click **MAX** for coins and for gems | Both become 999,999,999. | | |
| D8 | Type a number and click **Set** (or press Enter); try **Esc** while editing | Set saves exactly that number. Unsaved fields have a yellow border; Esc reverts. | | |
| D9 | Change a player's **level** with **Set** | The game shows the new level. Playing a match never lowers it. | | |
| D10 | Rename a player (✎) and change their character from the dropdown | The game shows the new name and character. | | |
| D11 | **Ban** a player who is logged in to the game | The game shows "Account suspended". The player can't start matches or log in. | | |
| D12 | **Unban** the player | The player can log in and play again. | | |
| D13 | Look at **Recent admin activity** | Every change above is listed. | | |
| D14 | Click **Log out** | You're back on the admin login page. | | |

### E. General

| # | Test | Expected | Result | Notes |
|---|---|---|---|---|
| E1 | Resize the browser window (narrow like a phone, and wide) | The game and admin panel stay usable. | | |
| E2 | Stop the server window while the game is open, then start it again | The game shows a connection problem, then works again. | | |
| E3 | Anything that looks wrong, ugly or confusing | Write it here. | | |

---

## Bugs found

Copy this block for each bug.

```
Bug #:
Test number (e.g. C5):
What I did (steps):
What I expected:
What happened:
Screenshot attached? yes / no
```

---

## Summary

| | |
|---|---|
| Tests passed (✅) | |
| Tests failed (❌) | |
| Biggest problems | |
| Other comments | |

## Known limitations (not bugs)

* **Payments** are not implemented on purpose. The Shop shows "Coming soon".
* The game is **single-device**: you play against computer players, not online.
* This test setup runs only on your own PC (`127.0.0.1`). Other devices can't connect.
