# Steal a Slime

A collect-and-steal tycoon for Roblox. Why this game: see [RESEARCH.md](RESEARCH.md). What players say about similar games and how we answered it: [FEEDBACK.md](FEEDBACK.md).

Buy slimes off the conveyor or roll the Slime Dispenser, they earn cash every second and grow bigger (even offline), raid other bases to steal theirs, shield your own, rebirth for permanent multipliers.

**What's in it**
- 32 slimes across 9 rarities (Common to Secret, plus code-only Exclusives), each with its own look: crowns, halos, horns, antennae and flapping wings that fit the slime (feathered angel wings, fire wings, leathery demon, dragon and bat wings). Auras grow with rarity: sparkles from Rare, a glowing ground ring from Epic, a breathing force-field shell from Legendary, orbiting orbs and flames from Mythic, and a second orbit with rising light for Divine and Secret. Evil slimes get red or purple auras.
- Mutations: Golden (x2), Lava (x3, Lava Storm), Diamond (x4), Candy (x5, Candy Party), Rainbow (x8).
- Traits (stack up to 3, multipliers add up): Sparkly, and event traits Midas, Meteor, Sugar, Rich, Clover. During an event, meteors strike slimes already in your pens and can give them that event's trait.
- Slime Dispenser: pay cash for a random slime, odds shown on the board next to it. 5x Luck boosts Rare+ odds (free for 10 minutes for new players, from codes, during Slime Rain, or bought).
- Codes menu: `RELEASE`, `SLIMETIME`, `LUCKY`, `FREESLIME`. Add more in `src/server/Services/Codes.luau` (server-only, so players can't read them early).
- Slime Index: collection book, +1% income per slime discovered.
- Merging: 3 identical slimes (hold R) fuse into one ★ slime with 3.5x income, up to ★★★.
- Daily rewards: 7-day login calendar (cash, luck, Grow Boost, and the exclusive Sunny slime on day 7). Missing a day restarts it.
- Raiding: thieves glow red with a THIEF tag; if the owner catches them, the slime bounces its way home.
- Effects: hopping belt slimes, bouncing pens, rarity reveals, confetti, screen flashes, camera shake, Slime Rain drops, sounds.
- Holidays (`Config.Holidays`): seasonal events that switch on by themselves from the UTC date. Halloween 2026 has ended and its content is removed; players keep the Halloween slimes and traits they earned. Next is ⛄ Winter Fest (Dec 10 to Jan 4, UTC):
  - Winter slimes on the belt and Dispenser: Snowy, Rudy, Gifty, Frostbite and the Mythic Aurora (30% of a roll when its rarity has one, odds on the Dispenser board). Players keep them afterwards.
  - Every 2nd server event is ⛄ Snowfall: heavy snow, 2x luck, Winter Gifts falling in the street and the ⛄ Frozen trait (x4). New slimes can also be 🧊 Frosty (x2.5).
  - Snow falls all event long, and the map gets snowmen, two big lit trees by the spawn, present piles and red, white and icy lights.
  - Code `WINTER` works only during the event. Winter shop rows (Start Snowfall 149 R$, Winter Pack 199 R$ with fixed contents) stay hidden until their IDs are in `Config.Products`.
  - Test in Studio with the debug command `holiday Winter` (`holiday calendar` to go back).
- 🎆 New Year countdown (`NewYearService`, `Config.NewYear`): every Jan 1 the whole game parties at midnight in London, New York and Los Angeles (00:00, 05:00 and 08:00 UTC). It needs no yearly setup.
  - A HUD chip counts down for the last two days, banners warn at 10, 5 and 1 minutes, and the last 10 seconds show in big numbers.
  - The party is 10 minutes of fireworks, 3x luck, 2x cash, 🎉 Party Poppers in the street and the 🎆 Firework trait (x4). Everyone there at midnight gets cash and a lucky roll (new players under the Rookie Shield get just the roll).
  - Anyone who plays on Jan 1 (until it ends in Los Angeles) gets the exclusive Fizzy slime once. New players get it after the first-time guide, and with full pens it waits for a free one.
  - Code `HAPPY2027` works from Dec 31 to Jan 7 (UTC). Debug command: `newyear`.
- 🏃 Runaway slimes (`RunawayService`, `Config.Runaway`): every 5 minutes (2.5 on a server with 3 or fewer players) a wild slime hops around the street for 50 seconds and the first player to catch it keeps it for free. Gives quiet servers something to chase when there is nobody to rob. Debug command: `runaway`.
- After a player's first rebirth the game asks once, with Roblox's own window, to add it to their favourites.
- Conveyor: slimes come out of the 🏭 Slime Factory (a machine with a glowing tunnel, goo tank and chimney) at one end and the unsold ones vanish into the toothed Recycler ("LAST CHANCE!") at the other. The belt has metal slats, and the rainbow arch is wide enough to clear the Slime Dispenser.
- Shop offers (`Offers.luau`): a small card with a Buy button appears at the moment an item helps (a shield right after being robbed, a cash pack when short on cash, more pens when full). At most one every 2.5 minutes, never during the first-time guide, never an unprompted purchase window.
- Shop: passes you own show OWNED, items without an ID yet are hidden. New: 🎁 Starter Pack (99 R$, one per player, fixed contents: Epic Toxic slime + 30 min 5x Luck + cash) and Mega Cash (999 R$). Create both as developer products in Creator Hub and paste the IDs into `Config.Products`.
- Gear shop (cash): Slap Hand (free), Speed Coil, Gravity Coil, Slime Trap (Rebirth 1), Slime Taser (Rebirth 2). Slapping or zapping a thief knocks your slime loose and it bounces home.
- Server events every 8 minutes: Golden Hour (Golden x10), Lava Storm (Lava mutation x3), Candy Party (Candy mutation x5), Cash Frenzy (2x income), Lucky Hour (3x luck). The world changes color and things fall from the sky.
- Playtime gifts: 7 presents that unlock from 2 to 60 minutes into a session, including free Dispenser rolls.
- Daily quests: 3 new goals a day (buy, roll, collect, merge, steal, slap, gifts), plus a bonus for finishing all three.
- Friend boost (+10% cash per friend in the server, up to +50%) and Premium boost (+10%).
- Fuse Machine (next to spawn): put in 3 slimes plus a fee, wait 10 minutes, get one slime whose rarity is based on the average you put in. Odds are shown before you fuse, and the best mutation is kept half the time.
- Base upgrades (permanent, kept on rebirth): Slime Food (+15% income per level), Stronger Shield (+15s lock), Bigger Base (+1 pen).
- Player levels: XP from everything you do, cash every level, luck every 5 levels, titles over your head from Slime Rookie to Slime Legend.
- Index milestones: finding 5, 10, 15, 20, 25 and 30 slimes pays out automatically.
- Squirming slimes: carried slimes wriggle, and the thief has to tap HOLD ON (or press F) in time or it slips free and bounces home. Rarer slimes squirm more.
- Revenge: get robbed and for 90 seconds the thief's shield can't stop you, you carry at full speed, and they glow red for you.
- Bounties: every steal puts a WANTED bounty on the thief; slap, zap or trap them to claim it.
- King Slime: a co-op boss every 12 minutes. Slap it with the whole server; everyone who helped gets paid and the top slapper gets a lucky roll.
- Rookie Shield: new players can't be robbed until they've earned $3K, rebirthed or stolen themselves.
- Nemesis: whoever steals from you twice becomes your Nemesis. Only you see the ☠️ over their head; you run 20% faster near them, their bounty pays you +50%, and stealing one back is an AVENGED! moment for the whole server.
- Slime Snacks: 5 snacks (Berry, Pepper, Honey, Crystal, Glowcap) drop from rolls, belt buys, quests, bounties and the King, or buy them in the 🍽️ Snack Bar. Feed 5 of one kind to a slime (hold G) and it evolves into a diet form (Juicy, Spicy, Sweet, Gem, Glowing) with a new look and x1.4 to x2.2 cash. A Diet Book counts every form you've made.
- Blackout: every 25 minutes the lights go out for 90 seconds. Free base locks stop working (bought shields and the Rookie Shield still hold), you get a flashlight, pen slimes glow, and the Gloom drifts through the street. If it touches you, you drop what you carry and wake up at home.
- Base Relics: 12 rule-changing charms (Common Crowd, Star Polish, Insurance, Sticky Floor, Lucky Charm, Quick Fuse...). Equip 3, they float above your base, and they reset on rebirth so every run is a new combo. Income relics add up, never multiply.
- Bases: 4 per side with gardens between them. Every base starts with a wood floor, posts, glowing entrance pillars, a rug and hedges, and gets nicer at rebirths 1-10, 12, 15, 20 and 25 (stone, flowers, lanterns, a gate, crystals, marble and gold, fireflies, banners, party lights, sparkles, a golden statue, a floating crown, golden pedestals, rainbow trim).
- Event drops: during every event themed boxes fall into the street and the first player to touch one gets it (Golden Crates, Lava Rocks, Candy Boxes with snacks, Money Bags, Clover Boxes with luck, and Glow Orbs with Glowcap snacks in a Blackout). Themed boxes can also give one of your pen slimes the event's trait. 8% are 🎁 Lucky Boxes (free roll 50%, big cash 30%, lucky roll 15%, relic 5%). Up to 8 pickups per player per event.
- Mini games at the ends of the street, for while you wait on a slime:
  - 🎣 Goo Pond: cast from one of 8 decks, wait for the bite, tap REEL in time. Catches are cash, snacks, luck, a free roll or (1%) a relic; odds are on the board.
  - 🔨 Whack-a-Slime: 2 machines, 30-second rounds. Click or tap slimes (golden = 3, bombs = -2). Score pays cash, 20+ adds a snack, 30+ adds luck. Server record on the screen.
  - 🗼 Sky Tower: a 38-step spiral jumping course with bounce pads. Touch the start pad, reach the chest at the top for a prize (every 15 min, 10% relic chance). Fastest climb is shown.
- ⛈️ Weekly Slime Storm: every Wednesday 23:00 UTC and Saturday 17:00 UTC (7 PM / 1 PM US Eastern), on every server at once, for 20 minutes. Storm-only slimes (Stormy, Thunderbolt, Tempest), 3x luck, 2x cash, ⚡ Charged trait strikes (x5), Storm Crates in the street, the King Slime, rain and lightning. Warnings at 10, 5 and 1 minute, and a countdown chip in the HUD. Change the times in `Config.Storm`.
- First-time guide: new players get 3 pinned goals with a glowing arrow (buy a slime, collect cash, lock the base), then a free roll. Tips after that come one at a time.
- 🌟 Slime Season: a free 30-tier reward track every calendar month (UTC). Season XP comes from quests, bounties, the King, mini games, steals, rebirths and more; tiers pay cash, luck, snacks, lucky rolls and relics, and tier 30 is the exclusive Starling slime. Tune it in `Config.Season`.
- Bases are big roofed buildings like Steal a Brainrot's: 68×68 studs, 18-stud walls with big glass panes all round (on both storeys) so you can see the slimes inside, a roof, a 20-wide front door, a slime-lab inside (glossy podiums in two rows either side of a river of green goo, goo dripping from under the ceiling, splats on the floor and two bubbling goo vats at the back), glowing ceiling panels and an LED strip round the walls in the base's colour (switched off in a Blackout), and the owner's avatar and name floating high above the roof (readable from across the map). Locking the base turns on red laser bars and makes the doorway solid for everyone except the owner (and anyone on a revenge run), using collision groups.
- Base skins: Stone Keep, Candy Castle, Frost Fort, Golden Fort and Galaxy Citadel unlock at 6/12/18/24/30 slimes in your Index. Tap the 🎨 stand by your door to switch.
- Rebirth base upgrades: rooftop garden (2), sweeping searchlights (3), a whole second storey reached by the Goo Spiral (a jelly staircase round a bubbling goo column) and a grand gate (4), an entrance-hall fountain (5), marble and gold (6), a penthouse on the roof (7), VIP rope line (8), party lights (9), a helipad with a spinning slime copter (10), golden statue (12), floating crown (15), golden pen pedestals (20), rainbow trim (25).
- Pens: 6 to start and +1 every rebirth, up to 16, split evenly: 8 on the ground floor and 8 on the second floor, which arrives at rebirth 4 (`Config.SecondFloorRebirth`). Each rebirth adds +100% income for good (x2, x3, x4...).
- Move slimes: press T on one of your slimes to pick it up, then T on a free pen to move it there, or on another slime to swap them.
- Rebirth prizes (Config.RebirthRewards): every rebirth grants a prize straight away, rising from a lucky roll to Legendary, Mythic and Divine slimes, and adds +10 s lock time.
- Clean HUD: a small cash bar and chips, the guide card near the bottom, and five main side buttons in the top-left. Roblox's chat window is moved to the bottom-left, because in its normal spot it covers those buttons and blocks clicks. ➕ MORE opens the rest and shows a badge when a hidden one needs you.
- Scenery: cobblestone paths to every base door, sidewalks along the belt, two slime fountains with benches, giant mushrooms, pine trees and rocks behind the bases, and rolling hills round the edge. Also a rainbow arch over the spawn, bunting across the street, picket fences, flower meadows, street benches, floating islands with waterfalls and hot air balloons.
- 🥊 Slap Shop (next to the belt): a market stall with a slime shopkeeper and every slap on display. Nine slaps, each unlocked by rebirth: Slap Hand, Jelly Glove, Sticky Slapper (slows), Bubble Bat (traps), Thunder Paddle (chain lightning), Frost Mitten (freezes), Meteor Mallet (launch + shockwave), Galaxy Gauntlet and King's Scepter (everything). You only carry your best slap.
- Steal alerts: someone walking into your base pings you (👀 INTRUDER). While a thief runs off with your slime, the sirens on your roof spin, the thief glows red through walls for you, a red trail points at them and a chip shows how far away they are.
- 📱 Phone alerts: when someone steals from you, Roblox can send a notification to your phone ("Bob stole your Dragon! Get it back..."). Players are offered this the first time they're robbed. Needs a one-time setup after publishing, see step 3b below.
- Brainrot names: every slime has a silly Italian-style name (Goopini Goopala, Draghettino Fiammifero, Re Slimone Supremo...) set in `Config.Slimes` as `name`. When you buy one from the belt or the Dispenser, Roblox's built-in text-to-speech says its name (the buyer hears it clearly, people nearby hear it quieter). Voices load on the server at start-up (`SlimeVoices`).
- Bought slimes hop to your base: they jump off the belt, hop along the street, up your path, through the door and round the fountain (or up the Goo Spiral) to their pen. Lamp posts were moved off the base paths so nothing stands in the way.
- 🎵 Music: 7 main songs play shuffled, and every event (Golden Hour, Lava Storm, Candy Party, Cash Frenzy, Lucky Hour, Slime Storm, Blackout, Slime Rain, the King Slime) switches to its own song until it ends. All tracks come from Roblox's licensed music library (APMOfficial), so they're cleared for any Roblox game. The 🎵 button in the bottom-right turns music off. Change songs in `Config.Music` and `Config.EventMusic`.
- Event weather: each event changes the sky (golden sunset, smoky lava sky with embers, pink candy clouds with sprinkles, a clear money-green day, a clover-green sky with floating sparkles, storm clouds, a purple boss sky).
- Friends: 💌 INVITE button opens Roblox's invite screen.
- Save safety: each save is locked to one server, so fast rejoins and server hops can't lose or duplicate slimes.
- Analytics: onboarding funnel (joined, bought, collected, locked, done) and events for steals, rebirths, mini games, the King, fusing and evolving. See them in Creator Hub > Analytics once the game is live.
- Global leaderboards by spawn: Top Earners and Top Thieves (they fill in once the game is published).

Store art: `marketing/icon_512.png` (game icon) and four thumbnails `marketing/thumbnail_*.jpg` (upload all four; Roblox shows each player the one they click most). Text stays out of the bottom strip, where Roblox draws the player count.

## Files

```
StealASlime.rbxl          Ready-to-open place file (built from src/ with Rojo)
default.project.json      Rojo project
src/shared/Config.luau    ALL tuning: prices, slimes, rarities, timers, pass/product IDs
src/shared/Util.luau      Number formatting, growth stage math
src/server/Main.server.luau            Startup, join/leave, offline earnings, daily streak
src/server/Services/MapBuilder.luau    Builds the map from code (belt, 8 bases)
src/server/Services/PlotService.luau   Bases, pens, income, collecting, shield, rebirth
src/server/Services/ConveyorService.luau  Belt spawns, buying, Slime Rain events
src/server/Services/StealService.luau  Raiding and carrying slimes home
src/server/Services/MonetizationService.luau  Game passes + dev products (ProcessReceipt)
src/server/Services/DataService.luau   DataStore saving
src/server/Services/DispenserService.luau  Slime Dispenser rolls and luck
src/server/Services/CodeService.luau  Codes
src/server/Services/Roller.luau  Rarity, slime and mutation rolls
src/server/Services/EventService.luau  Server events (Golden Hour, Lava Storm...)
src/server/Services/GearService.luau  Gear tools: slap, coils, trap, taser
src/server/Services/GiftService.luau  Playtime gifts
src/server/Services/QuestService.luau  Daily quests
src/server/Services/BoostService.luau  Friend boost
src/server/Services/LeaderboardService.luau  Global leaderboards
src/server/Services/Rewards.luau  Shared reward granting
src/server/Services/TraitService.luau  Event trait strikes on pen slimes
src/server/Services/FuseService.luau  Fuse Machine
src/server/Services/UpgradeService.luau  Base upgrades
src/server/Services/LevelService.luau  XP, levels and titles
src/server/Services/IndexService.luau  Index milestone rewards
src/server/Services/BountyService.luau  WANTED bounties on thieves
src/server/Services/BossService.luau  King Slime co-op boss
src/server/Services/NemesisService.luau  Nemesis rivals
src/server/Services/SnackService.luau  Snacks, feeding and diet evolutions
src/server/Services/BlackoutService.luau  Blackout event and the Gloom
src/server/Services/RelicService.luau  Base Relics
src/server/Services/BaseDecor.luau  How bases look at each rebirth
src/server/Services/DebugService.luau  Studio-only test commands (ServerStorage.Debug)
src/server/Services/FishingService.luau  Goo Pond fishing
src/server/Services/ArcadeService.luau  Whack-a-Slime
src/server/Services/TowerService.luau  Sky Tower obby
src/server/Services/EventDropService.luau  Themed boxes that fall during events
src/server/Services/PhoneAlerts.luau  Phone notifications when you get robbed
src/server/Services/SeasonService.luau  Monthly Slime Season track
src/server/Services/StormService.luau  Weekly Slime Storm schedule
src/server/Services/HolidayService.luau  Holidays: dates, decorations, trick-or-treat
src/server/Services/TutorialService.luau  First-time guide
src/server/Services/Analytics.luau  Creator Hub analytics events
src/server/Services/Signals.luau  Progress events shared by quests, XP and the Index
src/client/Effects.client.luau  Particles, reveals, sounds, bouncing
src/client/Hud.client.luau             All UI
```

## 1. Test it in Studio (10 minutes)

1. Install Roblox Studio and sign in with your Roblox account.
2. Open `StealASlime.rbxl` (File > Open from File).
3. **Home > Game Settings > Security:** turn on *Enable Studio Access to API Services* so saving works in tests. (Studio asks you to publish first; you can do step 2.1 below, then come back.)
4. Press **Play**. Buy a Goop off the belt (hold E), stand on the green pad to collect, try the red shield button.
5. To test raiding: **Test > Clients and Servers > 2 Players > Start**.
6. To try the paid features without paying: set `Config.StudioOwnsAllPasses = true` in `ReplicatedStorage > Shared > Config`. Set it back to `false` before publishing.

## 2. Publish (needs your account; I can't do this part)

1. **File > Publish to Roblox**. Name: *Steal a Slime*. Genre: Simulation. Description: see below.
2. **Game Settings > Places > Max players: 8** (there are 8 bases).
3. Fill the experience questionnaire in Creator Hub (maturity: Minimal) so it shows to all ages.
4. Make it **Public** in Creator Hub > your experience > Configure.

Suggested description: *Buy slimes, grow them into giants, and STEAL the best ones from other players! Lock your base before thieves strike. Slime Rain every 15 minutes: rare slimes x5!*

## 3. Turn on monetization

Creator Hub > your experience > **Monetization**:

- **Passes**: create these five, then paste each ID into `Config.GamePasses`:
  2x Cash (149), VIP (299), Extra Pens (149), Auto Collect (99), Auto Clicker (149).
- **Developer Products**: create these seven, paste IDs into `Config.Products`:
  5x Luck 15 min (79), Small Cash (25), Big Cash (99), Huge Cash (399), Shield 5 min (39), Grow Boost (49), Server Slime Rain (199).
- Prices in Roblox must match `price` in Config (Config's price is only what the shop button shows).
- Republish (File > Publish to Roblox) after pasting IDs.
- Also turn on **Private Servers** (Monetization > Private servers, e.g. 100 R$/month) and Premium Payouts happen automatically.

Need icons? Any square 512x512 image works; a screenshot of a glowing slime is fine to start.

## 3b. Turn on phone steal alerts (after publishing)

Roblox only allows this once the game has 100+ visits, and sends at most 1 per player per day.
1. Creator Hub > your game > **Engagement > Notifications > Create a Notification String**. Text: `{thief} stole your {slime}! Get it back in {experienceName}`. Copy its **Asset ID** into `Config.PhoneAlerts.stolenMessageId`.
2. Creator Hub > **Open Cloud > API Keys > Create API Key**: add the **user.user-notification** permission for this game (write), and copy the key.
3. Creator Hub > your game > **Secrets**: add a secret named `notifications_key` with that key, domain `apis.roblox.com`.
4. Studio > Game Settings > Security > **Allow HTTP Requests** on. Republish.

## 4. Getting players (the hard part)

New games get almost no traffic by default. In order of cost:

1. **Free:** post short clips of steals/rare drops on TikTok/YouTube Shorts (this is how Steal a Brainrot blew up). Tell friends; first players matter for the algorithm's retention signal.
2. **Sponsored ads in Creator Hub** (Ads Manager): start with ~1,000-2,000 R$ ($10-25) to get first data. Watch Day-1 retention in Creator Hub Analytics; aim for 15%+ before spending more.
3. **Update weekly**: a new slime or event each week. Games that stop updating drop fast.

## 5. Numbers to watch (Creator Hub > Analytics)

| Metric | Healthy target |
|---|---|
| Day-1 retention | 15%+ |
| Day-7 retention | 5%+ |
| Avg session | 15+ min |
| Payer conversion | 1.5-3% |
| ARPDAU | 1-3 R$ |

Tuning knobs, all in `Config.luau`: slime prices/income (pace), `GrowthStages` (how often players return), `RebirthCost`, `SpawnInterval`, rarity weights.

## Live ops: admin commands and Admin Abuse

Type these in game chat. They work for the game's owner, group members ranked 254+, anyone in `Config.Admins` (add moderator UserIds there), and you alone in Studio. Commands reach every server; put `here` first (`/admin here king`) to run one in your server only.

- `/admin event CashFrenzy 5` starts an event for 5 minutes
- `/admin abuse 30` starts Admin Abuse now: back-to-back events, slime boxes and a King Slime every third event
- `/admin king`, `/admin storm 3`, `/admin blackout`, `/admin drop 5`
- `/admin say text` shows a filtered banner to everyone

Admin Abuse also runs on its own every Saturday at 18:00 UTC (`Config.AdminAbuse`), with warnings at 10, 5 and 1 minute and a countdown chip on the HUD for the last day.

## Player polish

- **Loading screen** with the game's title, a bouncing slime, real progress and tips, instead of Roblox's grey default.
- **⚙️ Settings** (bottom-right): music and sound volume, Low Graphics (no shadows or post effects, a third of the particles) and screen shake. Saved with the player's data.
- **Favourite prompt**: once per account, after 8 minutes of play and never mid-steal (favourites help the game get recommended).
- **Community group perk**: set `Config.GroupId` to your group's id and members earn +10% cash.

## Under the hood

- Stolen slimes drop home if the thief moves faster than anyone legitimately can (teleport and speed exploits), and the server logs it. Knockbacks, shields and Blackout warps give a short grace so honest players never trip it.
- Robux purchases are only confirmed to Roblox once the player's data has saved; if a save fails, Roblox retries and the receipt id stops a double grant.
- Minigame luck, the arcade rest and the Sky Tower prize are timed in saved data, so leaving and rejoining doesn't reset them. The tower prize needs the checkpoints climbed in order.
- Prompts (steal, place, sell, feed, merge, lock) have a short per-player gap so spamming them can't lag the server.
- Playtime gifts, Goo Pond catches (20 per 15 minutes) and Dispenser rolls in progress are saved, so rejoining can't farm them and leaving mid-roll doesn't lose the slime.
- A slime being carried when its owner leaves (or the server shuts down) goes home with the owner's save. The last save before a server closes is waited for.
- Money leaderboards store a log of the value, so late-game totals past 9 quintillion still rank.
- A slime bouncing home when its owner leaves is still saved, and players whose data didn't load are kept off the leaderboards.
- Every remote goes through `Net.On`: per-player rate limit, argument size checks, and errors caught so one bad call can't break a handler.
- Economy and funnel analytics: every Cash source and sink, rebirths and levels go to Creator Hub > Analytics > Economy / Funnels once the game is published.
- GitHub Actions (`.github/workflows/check.yml`) builds the place, type-checks and compiles every script on each push. Tool versions are pinned in `rokit.toml`.

## Rebuilding after code edits

With [Rojo](https://rojo.space): `rojo build default.project.json -o StealASlime.rbxl`, or `rojo serve` + the Rojo Studio plugin to live-sync.
