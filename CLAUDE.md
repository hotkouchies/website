# Hot Kouchies website: notes for Claude

Public website for Hot Kouchies, a kolache bakery in Portland, Oregon. It's plain HTML, CSS and JavaScript with no build step.
Several people edit it, each from their own computer and Claude session. **README.md explains how to change the menu,
merch, order form, videos and brand files. Read it before editing any of those.**

## How a change goes live
- The website is the `v2/` folder. `netlify.toml` tells Netlify to publish it as-is.
- The repository is https://github.com/hotkouchies/website (public). Every push to `main` goes live on hotkouchies.com within a minute or two.
- Pushing publishes to the live site, so ask the person before you push.
- Netlify's free plan has 300 credits a month. Each publish costs 15, and visitor traffic uses the rest. If they run out, the whole site
  goes offline until the next month. Finish and check a batch of changes, then push once. Don't push small fixes one at a time.
- Someone else may have changed things. Run `git pull` before starting, and `git pull --rebase` right before `git push`.
- To show a change before it's live, open a pull request. Netlify gives it a free Deploy Preview link.

## Preview locally
Run `powershell -NoProfile -ExecutionPolicy Bypass -File .claude/serve.ps1 -Folder v2 -Port 5502`, then open http://localhost:5502.
Check a phone width (375 px) and the browser console. Orders never send from the preview.

## Rules from the client
- Every photo and video is real Hot Kouchies product. No AI-generated images. Printify's merch mockups are the one approved exception.
- The logo is the round peach badge. The old blueberry logo is retired.

## The repository is public
- Never commit passwords, API keys, customer orders or personal email addresses. Orders live in Netlify and the hello@hotkouchies.com inbox.
- Commit as your GitHub "noreply" address (GitHub > Settings > Emails), not a personal email.
- `.gitignore` only lets in the website and its helper files. Large originals, raw phone videos and recordings stay on the computer that has them.
  Don't force-add them. Make web-sized copies with the scripts in `tools/` before adding media to `v2/`.

## Things that break easily
- **Order form:** Netlify finds it by the form name `kouchie-order` and its field names in `v2/index.html`. Renaming them stops order emails until Netlify re-detects the form.
- **Domain and email:** hotkouchies.com is registered at Namecheap, and its email is Namecheap Private Email. Any DNS change must keep the MX and SPF (TXT) records, or email to hello@ stops.
- **Merch prices** are typed into `v2/js/merch.js` and don't update from Printify.

## Accounts
Everyone signs in with their own accounts. Never ask for, type or store passwords or verification codes.
