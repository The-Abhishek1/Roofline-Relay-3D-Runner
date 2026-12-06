# Roofline Relay: 3D Runner

![Roofline Relay courier vaulting a rooftop barrier](store-listing/feature-graphic-1024x500.png)

A portrait 3D runner built with Godot 4 and the Compatibility renderer. Finish deliveries across nine campaign courses, chase your fastest run in Ghost Race, or take World Tour through City, Forest, Desert, and Village routes. Choose branching paths, equip runners and outfits, and design courses in Route Workshop.

The Android package is `com.xcloak.rooflinerelay`. The [store listing assets](store-listing/) include the icon, feature graphic, and eight numbered phone screenshots. The [privacy policy template](privacy-policy.html) is a standalone HTML page. Replace `PRIVACY_CONTACT` with a public support address or URL before publishing it.

Open **Runners** to choose the helmeted Courier, scarf-wearing Kite, or robotic Forge. All three use the same controls and can wear your unlocked outfits. The rotating preview shows each model and its gear from all sides.

Switchyard has a moving train, Stormglass has rain and wind towers, and Apex Relay has illuminated spires. Choose **Low** scenery in Settings to reduce background detail, roof textures, weather, and pickup effects.

## Play

- On **Linux**, run `./build/RooflineRelay.x86_64` if the exported build is present. To work on the source, open `project.godot` in Godot 4.7.2 and press **F5**.
- On **Android**, the **Android** preset creates the test APK `build/RooflineRelay-Xcloak.apk` with the launcher label **Roofline Relay: 3D Runner**. It uses the package `com.xcloak.rooflinerelay` and has its own local save. The **Android Preview** preset creates `build/RooflineRelay-Preview.apk` with its separate preview package and save.

On desktop, use the arrow keys or WASD. Up or Space jumps. Down slides. Escape or P pauses. On a phone, swipe in the corresponding direction and tap **Pause** to stop the run.

Lime packages suspended above gaps are worth 150 points. Regular packages are worth 40, and reaching the finish adds 300.

Use **Courses** for the campaign, Ghost Race, Replay, and Practice. **Events** holds World Tour, Weekly Tour Cup, Forest Crossing, Phase Run, Reverse Relay, High Stakes, Daily Sprint, Weekly Circuit, Rush Run, Endless Run, Seed Sprint, Route Workshop, Blackout Run, and Missions. **Locker** opens Runners, Outfits, and Career. Settings is in the top right of the home screen. The interface uses Lato, distributed under the SIL Open Font License in `game/ui/Lato-LICENSE.txt`.

On Android, the startup artwork fills the portrait viewport. Swipe directly across event cards to scroll the Events list. Your position is restored when you return.

The Courses screen uses animated cover art and thumbnails rendered from the actual courses. Choose a tier, then tap a track thumbnail to select a route. Reduced camera motion in Settings also disables cover motion and animated score reveals.

Courses unlock in order. Finish Night Express to unlock **Expert** in the campaign picker, then take on Switchyard, Stormglass, and Apex Relay. Change lanes to dodge tall cargo stacks and run over gold boost strips for a short burst of speed.

Finish Apex Relay to unlock **Master**, which includes Freightline, Glassworks, and Skyworks. Moving cargo crosses the lanes on these routes. The green floor lights show a safe lane at your current speed. Earn Gold on all three Master courses for a one-time reward of 100 credits.

Campaign finishes earn Bronze or Silver based on score. Meet the course's displayed target and finish without a revive to earn Gold. Each course saves your best medal, score, and fastest finish without a revive. The two blue checkpoint gates compare your pace to that fastest run on replays.

Select a course and open **Mastery** to see its three goals for package pickups, airborne lime packages, and stunts. A delivery or Ghost Race finish without a revive earns credits the first time you meet each target. You can earn the goals on different runs. Open **Mastery** from the scorecard to see the last attempt's package counts, vaults, slides, and gap jumps.

Finish a campaign course without reviving to record a replay. Open **Ghost Race** on that course to chase the translucent courier from your fastest recorded run. The HUD tracks the gap between you, and a faster clean finish replaces the saved recording.

Select a course and open **Replay** to watch that same recording in Replay Theater. Drag the timeline or jump to either checkpoint. Switch between Chase, Side, and Overhead views, and watch at half, normal, or double speed. New recordings also preserve your runner, outfit, and package pickups. On a keyboard, Space plays or pauses, Left and Right seek by two seconds, C changes the camera, and V changes playback speed.

Open **Practice** to pick one of three sections on any unlocked course. Train at full speed or 75% speed, then retry the same section from its start. These unscored attempts are for training.

Choose **Endless Run** under **Events** for a new rooftop route each run. The pace rises as you go, and the scorecard tracks your best Endless score and farthest distance. Keep collecting packages on consecutive rows to build a multiplier up to ×3. Purple shields block one rail or beam. Cyan magnets collect regular packages across all three lanes for seven seconds. Jump over gaps and jump for the lime bonus packages.

Open **Locker → Gadgets** to choose an ability for Endless Run. **Impact Shield** is free and blocks one rail or beam hit. **Pulse Magnet** costs 120 credits and pulls in regular packages for seven seconds. **Focus Drive** costs 180 credits and reduces your running speed to 70% for five seconds. Pick up packages directly to fill the gadget meter. Tap **Activate** or press **E** when it fills. Direct pickups can charge it again during the same run.

**Overdrive** costs 240 credits. It adds 4 m/s to your speed and doubles package points for four seconds on activation. Open **Tune** on an owned gadget to compare Mk I, Mk II, and Mk III. Each upgrade costs credits and reduces the pickups needed to charge by one. Magnet, Focus, and Overdrive also last one second longer per upgrade. Mk III Impact Shield absorbs two hits. Seed Sprint's shared loadout uses the standard Mk I shield.

**Rush Run** starts with 16 seconds. Cyan gates add up to four seconds, and clearing a rail, beam, or gap buys more time. Clear another stunt within 4.5 seconds to build a chain worth up to ×4 points. Every third chained stunt adds extra time. Distance milestones at 250, 600, and 1,000 meters earn one-time credits. **Rush records** keeps your top five scores on this device.

Open **Blackout Run** under **Events** to race a 420 m course with a battery-powered headlamp. Tap the beam button or press **F** to switch between low and high beam. Low beam conserves charge, while high beam lights more of the road. Amber cells recharge the battery. Reach the finish to earn bonus points for your remaining charge. **Blackout records** keeps your farthest distance and top five finishes on this device.

Open **Events → Phase Run** to race a 485 m route with 14 color gates. Tap the phase button or press **Q** to switch between Cyan and Amber. A matching lane opens immediately. Passing through consecutive gates multiplies their points up to ×3. A bypass lane is safe and resets the gate chain.

Finish once, finish with a chain of six gates, and finish with every gate matched to earn up to 150 credits across the three one-time challenges. **Phase Records** keeps your five best scores, fastest finish, and farthest distance on this device.

Open **Events → Forest Crossing** for a 407 m run that leaves the city rooftops and enters a pine forest. At the signposted fork, stay left or center for **Riverbank**, or move right for the higher **Canopy** bridge. Watch for fallen logs. Canopy has more airborne cargo and a 180-point finish bonus. The trails rejoin near the forest finish.

The scorecard names your chosen trail. **Forest Records** saves each trail’s best score and fastest time. The first Riverbank finish earns 35 credits and the first Canopy finish earns 65.

Open **Events → World Tour** for an endless route through City, Forest, Desert, and Village. Regions change about every 200 m and the pace rises as you go. Stay left or center for Service Deck, Riverbank, Canyon Floor, or Market Lane. Move right for Skywalk, Canopy, Mesa Ridge, or Bell Tower. Upper routes have different obstacles and pay a point bonus when they rejoin the main track.

Your first clear of each region earns credits, for a total of 120. The World Tour briefing and scorecard save your best score and farthest distance on this device.

Open **Events → Weekly Tour Cup** to race an 814 m lap through all four regions. The route changes every Monday at midnight UTC. Players racing the same week get the same obstacles and gold speed pads. Choose between collecting packages for score and taking the pads to improve your time. Your first finish each week earns 60 credits.

The Cup keeps your top five finishes from this week and last week on this device. Score ranks first and time breaks ties. **Race your ghost** lets you chase your fastest finish and see the time gap live. The scorecard shows region times and includes **Copy result** so you can share a finished score and compare it with friends on the same route.

Open **Events → Online Cup** and connect to your group's Cup server. Start a ranked race and post your finish to compare your score with other players on that server. After posting, copy a friend invite. Friends on the same server can enter its eight-character code, race your target score, and view the challenge standings. Invites follow the current Weekly Cup route. [Host the Cup service](server/README.md)

Open **Locker → Season Pass** to equip gear earned with Season XP. Collect cargo and clear trails in World Tour or finish Tour Cup races to earn XP. The three milestones unlock Skyline Kit, Dune Scout, and Lantern Runner. Every 28-day season resets XP. Earned gear stays equipped and later seasons pay credits at milestones for gear you already own.

Open **Events → High Stakes** for a new rooftop route each attempt. Collect packages and bank their points at gold gates at 150, 320, 510, and 720 meters, multiplying your cargo by ×1, ×2, ×3, or ×4. Bank cargo to end the run, or push on through faster sections with full-width rails, beams, and gaps. A crash loses the run's unbanked cargo. On desktop, press **B** to bank or **Enter** to push on. Enter banks at the final gate.

The first time you bank a positive score at a gate, you earn its credits and any unclaimed rewards from earlier gates. **Records** saves your five best banked scores and farthest distance on this device. Faster times break score ties.

Open **Events → Reverse Relay** to race an unlocked campaign course from the opposite end. The obstacle order and left and right lanes are reversed. Collect a package on each consecutive row to build up to +3.2 m/s of momentum. Missing a row resets momentum. Gold boost strips give their usual short speed burst.

Each reverse course has its own best time and one-time medal rewards. Finish for Bronze, or beat the displayed times for Silver or Gold. Earning a higher medal also pays any unclaimed credits from the lower medals. Each run gives you one life.

Finish **The Takeoff**, then open **Weekly Circuit** under **Events** to race one City, one Expert, and one Master course with one life for the entire event. The lineup changes every Monday at midnight UTC. Keep collecting packages on every leg to reach the combined Silver or Gold target. Your first full finish each week earns 90 credits. **Circuit records** saves the best five finishes for this week and last week on your device, using the faster time to break score ties.

**Daily Sprint** gives everyone the same 360 m route for the UTC date. Jump over full-width orange rails and slide under full-width blue beams. Each attempt gives you one life. A finish earns a medal based on your score, and your first finish each day earns 60 credits.

Open **Seed Sprint** under **Events** to generate, type, or paste a six-character route code. Share it with a friend to race the same 540 m course. Everyone starts with the Impact Shield gadget and one life. Recent routes, best distances, and the five highest-scoring finishes per route are saved on your device. Faster times break score ties.

Jump for lime packages in Seed Sprint to gain a brief speed boost. Clear a route to save a ghost, then choose **Race ghost** on the route or scorecard to chase your fastest clear. The live gap compares your times at the same point on the course. A faster clear replaces the ghost, while the scorecard still ranks finishes by points.

Open **Events → Route Workshop** to design a 145 m course across 12 three-lane rows. Choose a tile and tap a lane to place a package, rail, beam, gap, shield, or boost. The draft saves as you edit. Use **Playtest** to try it, **Copy code** to share it, or **Paste code** to load a friend's course into your draft. **Undo** reverses the most recent changes, including imports. Playtest results show your distance, time, and score for that attempt.

Open **Route Library** in the Workshop and choose **Save current draft** to keep that layout as a named course. Select a saved course to race it, rename it, copy its code, or load it back into the editor. A library race leaves your draft in place. Each course tracks your farthest attempt and top five finishes on your device. Scores rank first, with faster times breaking ties.

**Missions** renew at midnight UTC. Collect packages across runs, reach the distance target in a single Endless run, and finish a delivery to earn credits automatically. Spend earned credits in **Outfits** to unlock Signal Flare and Glacier. Your sprint record, mission progress, and unlocks are saved on this device.

Open **Career** to see your rank, next promotion, and six badges. Scored runs grant XP for distance and packages. Delivery and Sprint finishes earn a bonus. Each promotion pays credits, up to Rank 8, **Relay Legend**. Saved campaign medals give returning players starting XP. The Daily Regular badge tracks Sprint finishes on three distinct UTC dates.

Open **Settings** from the course menu or the pause screen to adjust sound effects, swipe sensitivity, frame limit, scenery detail, and camera motion. Settings are saved on the device.

After crashing in a standard campaign run or Endless in the Android debug APK or Closed Testing build, choose **Watch test ad to revive** to request Google's demo rewarded ad. Earning the reward and closing the ad puts you in a clear lane before the obstacle and keeps your collected packages. Standard campaign runs and Endless allow one revive. [AdMob test ads](https://developers.google.com/admob/android/test-ads)

In the Android **Outfits** screen, Google Play supplies the price for Night Shift. To run a purchase test, configure the package `com.xcloak.rooflinerelay` and an active, non-consumable one-time product `night_shift` in Play Console, then use a license tester on a device with Google Play. The **Restore Google Play purchases** button checks existing ownership. [Google Play Billing tests](https://developer.android.com/google/play/billing/test)

The Linux build and the Godot editor have offline previews for both flows. Preview outfit unlocks are saved separately from Google Play purchases.

## Rebuild the Android APK

Install Godot 4.7.2's export templates and Android build template, JDK 17, the Android SDK, and Gradle 8.13. After installing the Android build template, build the plugin from the project folder and export a debug APK with the **Android** preset. Use the Godot-provided Android library as shown below. [Godot Android export guide](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_android.html)

```sh
gradle -p addons/roofline_android/native \
  -PgodotAar="$PWD/android/build/libs/debug/godot-lib.template_debug.aar" assembleRelease
cp addons/roofline_android/native/build/outputs/aar/roofline-android-release.aar \
  addons/roofline_android/roofline-android.aar
```

## Prepare a Google Play release

Both Play presets use `com.xcloak.rooflinerelay` and the listing title **Roofline Relay: 3D Runner**. [Set up an app in Play Console](https://support.google.com/googleplay/android-developer/answer/9859152)

| Play track | Godot preset | Advertising |
| --- | --- | --- |
| Closed testing | Android Play Closed Testing | Google test ads |
| Production | Android Play | Live ads from the local AdMob configuration |

```sh
mkdir -p build
godot --headless --path . --export-release "Android Play Closed Testing" build/RooflineRelay-Closed-Testing-unsigned.aab
godot --headless --path . --export-release "Android Play" build/RooflineRelay-Play-unsigned.aab
```

Debug builds also use [Google’s test ads](https://developers.google.com/admob/android/test-ads). For live ads, create `local/admob.cfg`. Use the publisher prefix, the digits after `~` in the app ID, and the digits after `/` in each ad unit ID. Production ads are disabled when a valid configuration is unavailable.

```ini
[production]
publisher="ca-app-pub-<publisher digits>"
app="<app ID digits>"
REWARDED="<rewarded unit digits>"
BANNER="<banner unit digits>"
INTERSTITIAL="<interstitial unit digits>"
APP_OPEN="<app-open unit digits>"
```

Rewarded ads offer a revive. An Events banner sits above the event list. Interstitials can appear after returning to Courses from eligible race results. App-open ads can appear when returning to the home menu after time in the background. The game requests ads only when Google's consent SDK allows it. **Privacy choices** appears on the course menu when the SDK requires it. [AdMob consent setup](https://developers.google.com/admob/android/privacy)

Sign the unsigned bundle for your track with the app’s registered Play upload key. Keep the keystore and its password in a private backup. Git ignores `signing/`, `local/`, and the generated bundles under `build/`. [Android app signing](https://developer.android.com/studio/publish/app-signing)

```sh
jarsigner -keystore signing/roofline-relay-upload.p12 \
  -signedjar build/RooflineRelay-Closed-Testing-signed.aab \
  build/RooflineRelay-Closed-Testing-unsigned.aab roofline-relay-upload
```

Use Play Console's internal testing track and license testers for `night_shift`. Add server-side purchase verification before offering the outfit to paying users. [Play Billing tests](https://developer.android.com/google/play/billing/test) · [Play Billing security](https://developer.android.com/google/play/billing/security)
