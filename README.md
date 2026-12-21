# Hot Kouchies website

| Folder | What's in it |
|---|---|
| `v2/` | **The website.** Everything in here gets published, except `_phone-preview.html` (a local phone-frame preview). |
| `tools/` | Helper scripts (Windows PowerShell). |
| `v1/` | First version, built from the original mockup. Kept for reference only. *(This PC only)* |
| `photo-originals/` | Full-size originals: `real/` (product photos), `peach-logo-hires.png` (the client's logo), `ai-archive/` (old AI-generated images, **not used on the site**). *(This PC only)* |
| `brand-toolbox/` | Extras made for the old blueberry logo (not used). *(This PC only)* |

Preview v2 locally: `powershell -ExecutionPolicy Bypass -File .claude/serve.ps1 -Folder v2 -Port 5502`,
then open http://localhost:5502

## Publishing changes

The site is stored on GitHub at **github.com/hotkouchies/website** (public), and Netlify publishes it.
Every push to the `main` branch goes live on hotkouchies.com a minute or two later.

- **Only the website goes to GitHub.** `.gitignore` lets in `v2/`, `tools/`, this README, `CLAUDE.md`, `netlify.toml`
  and the preview script. Originals, raw phone videos and screen recordings stay on whichever computer has them.
- **The repository is public.** Never put passwords, keys, customer orders or personal email addresses in it.
- **Batch your changes.** Netlify's free plan has 300 credits a month. Each publish costs 15, and visitor traffic uses
  the rest. If they run out, the site goes offline until the next month. Check changes in the local preview, then push once.
- **Get the latest first.** Several people edit this site: run `git pull` before you start and before you push.

**Rule: everything on the site is real product.** Photos and video are of actual Hot Kouchies kolaches;
the logo is the client's peach badge. Don't add AI-generated images to `v2/`.

---

## Changing the menu

Everything about the menu lives in **`v2/js/menu.js`**. The page builds itself from that list.

### Add a Kouchie
1. **Get a photo.** Shoot it **vertically on a phone** (menu cards are portrait, 4:5),
   with the kolache in the middle of the frame, since the top and bottom edges get trimmed a little.
   Save the original in `photo-originals/real/`.
2. **Make it web-sized.** From the `HotKouchies` folder, run (swap in your file and name):
   ```
   powershell -ExecutionPolicy Bypass -File tools/add-photo.ps1 -Source "photo-originals\real\new-kouchie.jpg" -Name new-kouchie -Width 900
   ```
   This saves `v2/assets/menu/new-kouchie.jpg` (about 150–250 KB).
3. **Add it to the list.** In `v2/js/menu.js`, copy the TEMPLATE block, fill it in, and set
   `photo: "new-kouchie"` (the same name you used in step 2).

No photo yet? Add it anyway. The menu shows a "Photo coming soon" tile until the photo exists.

### Remove or pause a Kouchie
- **Gone for good:** delete its block in `menu.js`.
- **Seasonal / sold out:** set `available: false`. Set it back to `true` to bring it back.

### Change a recipe, name, price or description
Edit that item's fields in `menu.js`. `ingredients` is the line shown under the description.
Leave `price: ""` to hide the price.

### Swap a photo
Run step 2 again with the same `-Name`. It overwrites the old photo. Nothing else changes.

### New categories
`type` is usually `"savory"` or `"sweet"`, but any word works (e.g. `"seasonal"`).
A filter button appears automatically for each type on the menu.

---

## Order form (Feeding a crowd?)

Boxes of 12 only. Each box is two half dozens: 6 savory + 6 sweet, 12 savory, or 12 sweet, with one or two kinds per box.
The dropdowns build themselves from `v2/js/menu.js`, so adding, renaming or hiding a Kouchie there updates the form too.

**Where orders go:** hello@hotkouchies.com, through Netlify Forms (form name `kouchie-order`). It starts working once the site
is hosted on Netlify. To finish it there:
1. Turn on form detection (Forms > Form detection), then deploy.
2. Add an email notification for `kouchie-order` to hello@hotkouchies.com.
3. Open that inbox and click **Confirm** in Netlify's email. Nothing is delivered until then.
4. Place a test order on the live site.

Replying to an order email goes straight to the customer. If sending fails, the customer sees a link that emails the order instead;
that address is `ORDER_EMAIL` in `v2/js/main.js`. In the local preview, orders never send.

**Domain:** hotkouchies.com is registered at Namecheap, and its email runs on Namecheap Private Email. When pointing the domain
at the website, keep the existing MX and SPF (TXT) records or email to hello@hotkouchies.com stops.

---

## Merch

Merch is sold through our Printify Pop-Up Store: https://hot-kouchies.printify.me
Clicking an item on the site opens its page there. Sizes, cart, payment, printing and shipping all happen at Printify.

Everything about the Merch section lives in **`v2/js/merch.js`**:
- Each page load shows a random 8 from the list (`MERCH_SHOW`). **Shop All Merch** opens the full store.
- **To add an item:** publish it in Printify, copy a block in `merch.js`, and fill in the name, price, link and photo address.
- **To pin specific items:** set `MERCH_SHUFFLE` to `false` and put the ones you want first in the list.
- **To keep an item out of the mix:** set its `available` to `false`.
- **Prices don't update by themselves.** If a price changes in Printify, change it in `merch.js` too.
- Photos load straight from Printify, so there's nothing to resize or upload.

---

## Videos

- **Header:** `v2/assets/video/hero-real.mp4` (boxed kolaches), poster `hero-poster-real.jpg`.
- **Catering (Feeding a crowd?):** `v2/assets/video/catering-box.mp4` (box opening, from `1000013937.mp4`, 0.6-6.8 s), poster `catering-poster.jpg`.

Both loop with a crossfade and only play while on screen.
Phones usually record in HEVC/H.265, which many browsers can't play, so convert new clips first:
```
powershell -ExecutionPolicy Bypass -File tools/convert-video.ps1 -Source "VID_xxx.mp4" -Out "v2\assets\video\hero-real.mp4" -Start 0 -Stop 2.6 -Poster "v2\assets\photos\hero-poster-real.jpg"
```
- `-Start` / `-Stop` trim the clip (seconds). Keep it short (2–6 s); the page loops it with a crossfade.
- `-Poster` saves a still shown while the video loads. Add `-PosterAt 2.5` to grab a later frame.
- No cropping needed: the page shows the center of the video and trims the edges to fit each screen.
- Uses Windows' built-in video converter, so it only runs on Windows.

---

## Footer

In `v2/index.html`, near the bottom:
- **Social links:** Instagram (@hotkouchies) and TikTok (@hot.kouchies). Facebook and YouTube icons are commented out, ready to
  switch on: uncomment the line and put in the real address.
- **Say Hello** column shows hello@hotkouchies.com.
- **Newsletter signup** is commented out until there's a newsletter. It doesn't save anything yet: connect it to Netlify Forms
  (like the order form) before bringing it back.

---

## Brand files (`v2/assets/brand/`)

All made from `photo-originals/peach-logo-hires.png` by `tools/make-peach-assets.ps1`.
If the client ever sends an updated logo, replace that file and re-run the script.

| File | Use |
|---|---|
| `peach-badge-full.png` | Round peach badge, transparent corners, full size. Print, social, anything big. |
| `peach-badge.png` | Same, 800 px. Used in the hero. |
| `logo-base.png` + `logo-peach.png` + `logo-spark-l.png` + `logo-spark-r.png` | Header logo, split into layers so the peach jiggles and the sparkles twinkle on hover (and once on page load). |
| `icon-32.png` / `icon-192.png` / `icon-512.png` | Peach on a brown disc. Browser tab, social profile. |
| `icon-180.png` | iPhone home-screen icon (on cream). |
| `icon-anim.png` + `icon-anim-peach.png` | Button icon layers (the peach jiggles on hover/tap). |

Brand colors live at the top of `v2/css/styles.css`: chocolate brown, burnt orange, mustard, cream,
and olive green `#5F7D2C` (from the badge's "FRESH. HOT. STUFFED.").
