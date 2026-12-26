# Putting the game online with Cloudflare Pages

For the owner. No programming needed. It takes about ten minutes the first time and two minutes for every update.

**How far this is checked.** The steps and numbers come from Cloudflare's own documentation, read on 26 December 2026. We could only read it as extracts in a web search, because the pages themselves could not be opened from here. Buttons may have a slightly different name today. Lines marked *(unchecked)* are what we know from experience and did not find in the documentation. Nobody has uploaded the game to Cloudflare yet.

## What you need

1. A free Cloudflare account: https://dash.cloudflare.com/sign-up
2. The finished folder of the game. Ask for it with these words: "Make the web build for Cloudflare." (For whoever makes it: `python3 web/build.py <folder>`, **without** `--artifact`. The folder of the preview is a different one and does not belong here.)

The folder holds 26 files, 32 MB together, the largest 10 MB. Cloudflare's limits for this way are 1,000 files and 25 MB per file, so there is room.

## The first time

1. Sign in at https://dash.cloudflare.com.
2. Open **Workers & Pages** on the left.
3. Press **Create application**. Look for **Pages**, then **Get started** at **Drag and drop your files** (it may be called "Upload assets" or "Direct Upload").
4. Type a project name. It becomes the address: `hypergiant` gives `hypergiant.pages.dev`, if nobody has it yet. The name of a project cannot be changed later *(unchecked)*.
5. Drag the **folder** into the field, or a zip of it. The file `index.html` has to be directly inside, not one folder deeper.
6. Press **Deploy site** and wait for the address.
7. Open the address on your phone and hold the phone sideways.

Source: https://developers.cloudflare.com/pages/get-started/direct-upload/

**Anyone who has the address can play.** The address is public. Only the addresses of trial versions ("preview") can be closed with one switch; closing the main address takes more steps, see "Known issues" in the documentation: https://developers.cloudflare.com/pages/platform/known-issues/

## On the phone

- **iPhone (Safari):** Share button, then **Add to Home Screen**. Start it from the new icon: only then does it fill the whole screen.
- **Android (Chrome):** the menu with three dots, then **Install app** or **Add to Home screen**. Or press the full screen button at the top right of the game's menu.
- After the first complete visit the game also starts without a network. Stay on the page for about a minute the first time.

## A new version

1. **Workers & Pages**, then your project.
2. **Create a new deployment** (or "Create deployment").
3. Choose **Production**. "Preview" puts it at a second address for trying it out, and the real one stays as it is.
4. Drag in the new folder, the whole one, and press the button to deploy.

People who have played before get the new version **at their second start**: the first start still shows the old one and loads the new one meanwhile. Nobody has to delete anything. We tried this here with two builds: it worked, and it loaded only the files that had changed.

**Something is wrong with the new version?** Open the project, then **Deployments**, find the last good one under "All deployments", open its menu and choose the rollback. It only works for versions that were in Production. Source: https://developers.cloudflare.com/pages/configuration/rollbacks/

## What it costs

- **Nothing**, with the free plan. Files like ours ("static assets") are free without a limit on requests, and Cloudflare does not charge for the amount of data. Source: https://developers.cloudflare.com/pages/functions/pricing/
- The free plan allows 20,000 files per site and 25 MB per file. Source: https://developers.cloudflare.com/pages/platform/limits/
- An address of your own, such as `your-game.com`, is the only thing with a price: usually about 10 to 15 dollars a year *(unchecked)*. You add it in the project under **Custom domains**. Source: https://developers.cloudflare.com/pages/configuration/custom-domains/
- If Cloudflare ever asks for a card for this, stop and ask us: the game does not need it.

## Good to know

- Cloudflare now recommends its other product, **Workers**, for new projects (https://developers.cloudflare.com/pages/). Pages still works and is the simplest for a folder, so we stay with it.
- A project made by drag and drop cannot be connected to GitHub later. You would make a new project then.
- The folder holds a file named `_headers`. It tells Cloudflare which files phones may keep. Leave it in. Source: https://developers.cloudflare.com/pages/configuration/headers/
- The game itself sends nothing anywhere: no accounts, no counting of visitors, no advertising. Settings and button places stay on the phone. Like every host, Cloudflare sees which addresses ask for the files.

## If it does not work

| You see | Do this |
|---|---|
| "This browser is too old" | Update the phone. It needs Safari 16.4 or newer, or a current Chrome or Firefox |
| A page that says "not found" | `index.html` is one folder too deep. Upload the inner folder |
| Still the old version | Close the game completely and start it twice |
| No sound | Tap once. On an iPhone also look at the silent switch on the side |
| It crashes on an iPhone after a while | Start it again. It then plays its sounds in another way by itself (a known fault of the engine). Tell us the phone and how long it ran |
| Fighters are invisible on an Android phone | Tell us the phone. Then try the address with `#skin=cache` at the end, and once with `#skin=fresh` |
| Slow or jerky | Hold the pause button for a second: the page shows the pictures per second. Send us a photo of that |
