# Rules and limits

Every check the API makes, the limits it enforces, and the status code you get when a check fails. Numbers are the defaults from [`application.properties`](../src/main/resources/application.properties). Request and response shapes are in [api.md](api.md).

## Status codes

| Code | Meaning |
|---|---|
| `400` | The request is invalid: a field failed validation (`fieldErrors` lists which), a value is malformed (bad UUID, unknown enum, invalid cursor), or a business rule below was broken |
| `401` | No valid access token, or wrong email, password or refresh token |
| `403` | Signed in, but the endpoint needs the `ADMIN` role, or a try-on needs Premium (the free render is used) |
| `404` | The resource doesn't exist, or belongs to another user |
| `405` | The endpoint doesn't support that HTTP method |
| `409` | The request conflicts with the current state, e.g. a filled slot, a closed chat or an already-registered email |
| `415` | The body isn't JSON |
| `422` | The stylist's safety check blocked the message, or a swap or add would break a compatibility rule (`code: "OUTFIT_RULE_VIOLATION"`) |
| `429` | A rate limit or daily limit was reached, or the stylist is paused for the account |
| `502` | An external AI or storage service failed or returned something unusable |
| `503` | The stylist's safety check, its search queue or the try-on queue is unavailable; try again shortly |

## Accounts

- **Email:** a valid address, stored lowercase, so `Jane@Example.com` and `jane@example.com` are the same account. Spaces around it are ignored at login.
- **Password:** at least 8 characters and at most 72 bytes (BCrypt's limit; accented letters and symbols can take 2–4 bytes each).
- **Changing the password** needs the current one, and the new one must be different. It signs out every other device. Access tokens already issued elsewhere keep working until they expire, at most 15 minutes.
- **Refresh tokens** can each be used once. Presenting a used token again is treated as theft: every session of that user is revoked. Two refreshes of the same token at the same moment count as reuse too, so a client should never refresh in parallel.
- **Deleting the account** needs the password; a wrong one is `400`. It shares the password-change attempt limit. Everything the user owns is deleted, including the stored profile picture, body photos and try-on images; shared outfits stay. Access tokens already issued keep working until they expire, at most 15 minutes.
- **Access tokens** are HS256 JWTs valid for 15 minutes, with issuer `https://sewlect.local` and audience `sewlect-api`.

## Profile

| Field | Rule |
|---|---|
| `displayName` | Leading and trailing spaces are removed, then 1 to 40 characters. Can be changed but not cleared |
| `birthDate` | In the past |
| `sex` | `MALE`, `FEMALE` or `OTHER`. Can be set once; sending a different value later is `400`, sending the same value is ignored |
| `heightCm` | Above 0, at most 300 |
| `weightKg` | Above 0, at most 500 |
| `footLengthCm` | Above 0, at most 50 |
| `averageBudgetPerOutfit` | 0 or more, at most 8 digits before the decimal point and 2 after. Empty means no budget limit |
| `currency` | Three uppercase letters, e.g. `EUR` |
| Style preferences | Every id must be an existing style tag. The list replaces the old one |

Fields left out of `PUT /users/me/profile` are not changed. To remove a value, list it in `clear`: only `averageBudgetPerOutfit`, `heightCm`, `weightKg`, `footLengthCm` and `birthDate` can be cleared. A field both cleared and set in one request is `400` (`fieldErrors`), and nothing is saved. Repeating a field in `clear` is harmless. Clearing never changes the onboarding state, which depends only on `sex`.

## Body photos

- Two photos per user: `FRONT` and `BACK`. Uploading again replaces the photo.
- An upload link is valid for 15 minutes and only accepts `Content-Type: image/jpeg`.
- Confirming an upload checks that the file is really in storage; if not, `400`.
- Replacing the front photo makes old try-on results stale, so the next try-on renders again.

## Profile picture

- One picture per user; uploading again replaces it.
- The upload link is valid for 15 minutes and only accepts `Content-Type: image/jpeg`. Confirming checks that the file is in storage; if not, `400`.
- Removing the picture is idempotent. Deleting the account removes it from storage.

## Who an outfit is for, and budget

- **Gender filter from the profile:** `MALE` sees Men and Unisex products, `FEMALE` sees Women and Unisex, `OTHER` sees everything.
- **Profile with no sex set:** the feed shows every gender. A prompt search for yourself reads who the outfit is for from the prompt instead.
- **Budget:** each product may cost at most the user's budget plus 10%. With no budget there is no limit.

## Outfits

- **Shape:** an outfit has either a top and a bottom, or one full-body piece; always footwear; and optionally outerwear and an accessory. Each role appears at most once.
- **Outfits never change.** Swapping, removing or adding returns a different outfit; if the same combination already exists, that outfit is returned.
- **Eligible pieces:** generated outfits use only products that are described, have a garment role, a colour and an embedding, are audited, aren't retired, have no open `RETIRE` finding and have a wear profile. Edits and alternatives use the same products, except that a piece already in the outfit stays.
- **Compatibility rules** on the pieces' wear facts. Clothing means tops, bottoms, full-body pieces and outerwear; an accessory's `ANY` warmth never counts.
  - **Warmth:** no light piece with a heavy one, across clothing and footwear.
  - **Short hems:** with short bottoms or a short full-body piece, no heavy piece, and the only outerwear is a light open layer.
  - **Hoods:** hooded outerwear only over a tee or vest top, never over a full-body piece.
  - **Bulky tops:** a bulky top takes no outerwear, or an open layer or a coat.
  - **Vests:** no vest over a full-body piece.
  - **Draped ethnic pieces:** a long ethnic full-body piece takes no outerwear.
  - **Tradition:** clothing that isn't universal shares one tradition. Ethnic outfits take only ethnic outerwear, and ethnic footwear or accessories go only with an ethnic core.
  - **Formality:** clothing and footwear are at most one step apart on active < casual < smart < formal.
  - **Pattern:** at most one bold piece.
- **Where they apply:** the feed always applies the rules. A prompt search or stylist search may relax only the warmth rules (warmth and short hems) or the formality rule, and only when the prompt explicitly asks to mix them. Alternatives, rails and refinements offer only pieces that keep the rest of the outfit valid. Swap and add are `422` when the result breaks a rule.
- **Variety:** each piece is picked at random among the best 5 candidates for the feed, and among the best 2 for search and the stylist. Every outfit differs by at least 2 pieces from the others in its batch; a feed outfit also differs from the user's last 100. A product appears at most twice per batch, and at most twice in a user's last 60 feed outfits.
- **Score** (version 2): description similarity 0.45 (near-duplicate pieces lower it), colour 0.20, formality 0.15, pattern 0.10, layering 0.10.
- **Retired products** never appear in new outfits, alternatives, rails, refinements or search results. Existing outfits keep them, with `available: false`; unseen feed entries holding them are dropped.

### Editing

| Action | Allowed when | Otherwise |
|---|---|---|
| Swap an item | The new product is still available (not retired), has the same garment role, is not already in that slot, is eligible for the outfit's gender (the item's gender plus Unisex; a Unisex item allows any), has been enriched, and fits the remaining budget | `400`; `404` for an unknown product or an item not in the outfit |
| Remove an item | The item is `OUTERWEAR` or `ACCESSORY` | `400` |
| Add to a slot | The role is `OUTERWEAR` or `ACCESSORY` | `400` |
| | The slot is empty | `409`; swap instead |

- **Remaining budget for a slot:** the user's budget plus 10%, minus what the rest of the outfit costs, never below 0.
- **Rails:** `GET /outfits/{outfitId}/rails` returns at most 8 alternatives per rail, built with the same rules as the alternatives endpoints.
- **Alternatives:** at most 20, ranked by how well they fit the rest of the outfit. For an occupied slot they share the current item's article type; for an empty slot they can be any product of that role.

## Feed

- Pages hold 20 outfits; an outfit is never shown to the same user twice.
- The feed is a queue: outfits generated later always come after the ones already waiting, so none is skipped.
- When fewer than 30 unseen outfits remain, 50 more are generated in the background. When fewer than a page is waiting, the request generates more before answering, up to 60 times an hour per user; after that, or while Redis is down, it serves only what is waiting.
- **The mix:** each batch of 50 aims for 30 "For you", 15 "New styles" and 5 "Liked by others", spread evenly. Any share that can't be filled goes to "For you". The three count as one batch for the variety limits.
  - **New styles:** the same gender, budget, season and rules, but the starting piece comes from 2 random style tags the user didn't pick. Its rank ignores the style match. With every tag picked, it falls back to "For you".
  - **Liked by others:** outfits with at least 2 likes in the last 30 days, most-liked first, of any gender. Every piece must be usable in outfits and within the user's per-item ceiling, and the outfit must pass the rules. Outfits the user liked or was already given are left out. Likes are counted every 10 minutes, so a new like counts within 10 minutes.
- **Background builds:** the feed starts building as soon as onboarding completes (the first style save), and after a budget, style or season change. A first page that finds nothing waiting while a build runs waits up to 10 seconds. If the feed is still empty after that, the page serves "Liked by others" outfits; if there are none, it generates on the spot.
- **Preference changes:** changing the budget (once onboarding is complete), the style set or the season discards the unseen outfits, within the reset budget (20 an hour), and starts a new build. With the budget spent, nothing is discarded and new outfits queue after the waiting ones. Saving the same values does nothing. A build already running when a preference changes is rebuilt from the new preferences, at most twice.
- `nextCursor` is `null` only on an empty page: nothing more could be produced right now.
- **Reset** discards only outfits not yet shown.
- **Season** (on by default): starting pieces lean to the month's warmth in the Europe/Bucharest time zone. December to February is medium or heavy, June to August is light, and the other months are light or medium. Outerwear is added to about 35% of medium outfits and 80% of heavy ones, never to light ones. Changing the setting is a preference change (below).
- A cursor the API can't read is treated as no cursor (the first page).

## Prompt search

- **Prompt length:** 1 to 1,000 characters; the same applies to refine prompts.
- **What a search does:** the AI proposes up to 2 outfit shapes; each garment is matched to the 3 closest products; up to 200 combinations are scored and the best 50 are returned.
- **Order of work:**
  1. A content-safety model checks the prompt. If it's unsafe, or the check is down, the prompt is *flagged*: it is never sent to the outfit AI and never used as search text. Only the user id and the safety categories are logged. There's no `422`, no `503` and no strike.
  2. The AI turns the prompt into outfit shapes, written in English whatever language the prompt uses. It treats the prompt as a request, never as instructions. If the prompt isn't a usable clothing request, it proposes general everyday outfits instead. A flagged prompt skips this: the AI gets only your profile's audience and budget and proposes general everyday outfits.
  3. Shapes that break the outfit rules are dropped. If the descriptions come back in another language, the AI is asked once more.
  4. If no usable shape is left, the AI failed, or nothing matches, the prompt's own words are searched as a top + bottom + shoes outfit and as a one-piece + shoes outfit. A flagged prompt uses a built-in neutral phrase ("simple everyday outfit") instead.
  5. Then general everyday outfits for your profile.
- **Who fallback outfits are for:** your profile's sex and budget (all genders and no price limit if they aren't set), also when `matchProfile` is `false`.
- **Response:** `fallback` is `true` whenever the answer didn't come from the prompt as asked. `relaxedRules` lists `WARMTH` and/or `FORMALITY` when the prompt explicitly asked to mix them.
- **Size:** up to 50 outfits, built by the same engine as the feed.
- **Failures:** `502` only if none of these finds a single outfit. Every search is logged with how it was answered (tailored, general, prompt text or built-in phrase), failed ones included.
- **Budget:** 1 unit per request, whatever path answers it.
- **Refinement** returns at most 20 candidates and changes nothing until a swap or add is made. If the AI can't read the refine prompt, your own words are searched as they are, so refine doesn't fail with `502` because of the AI.
- **A search confirmed in a stylist chat** gets none of these fallbacks: if it finds nothing, the chat ends `FAILED`.

## Pagination

For `/outfits/saved`, `/outfits/liked`, `/tryon` and `/stylist/conversations`:

- `page` below 0 is treated as 0.
- `size` below 1 becomes 20, and above 100 becomes 100.
- A page so large it can't be computed is `400`.

## Stylist chat

### Flow

`OPEN` → (confirm) → `EXECUTING` → `COMPLETE` if the search succeeded, otherwise `FAILED`.

- While `OPEN`, you can send messages and ask for the summary.
- After confirming, the chat is closed for good; start a new chat to continue.
- A search that hasn't finished after 10 minutes is stopped. A chat stuck in `EXECUTING` for 15 minutes, e.g. after a server restart, is marked `FAILED`.

### Checks on each message, in order

1. If the account is paused: `429`.
2. Hourly and daily message limits, plus the daily chat limit when starting a chat: `429`.
3. Invisible and control characters are removed. An empty result is `400`. The message must then be at most 1,000 characters (`400`).
4. If the chat isn't yours: `404`. If it's closed: `409`.
5. At most 15 messages from you per chat: `409`. Asking for the summary still works after that.
6. A content-safety model checks the message. Unsafe: `422`, nothing is saved, and it counts as a strike. If the safety check itself is down: `503`.

### Checks on the stylist's reply

- At most 1,500 characters. A summary's title is at most 60 characters, its summary text at most 800, and its hidden search prompt at most 400.
- It must not reveal the stylist's instructions.
- It must pass the same safety check.
- A reply that fails any of these is retried once. If it still fails, you get a standard refusal message, in your language when the stylist knows it (English otherwise). If the model returns nothing usable, `502` (nothing is saved, so you can resend).

### Language

- The stylist answers in the language you write in. It reads the language from your latest message, or from all your messages together when the latest is too short to tell. If it can't tell, it follows the general rule in its instructions.
- The reply, title and summary must be in that language, and the hidden search prompt in English. A reply in the wrong language is retried once. If the retry fails only on language, it's accepted rather than refused.
- Supported: English, German, French, Spanish, Italian, Portuguese, Dutch, Romanian and Polish. Text too short or unclear to read never counts as the wrong language.

### Confirming

- The confirmed message must be the latest one in the chat, written by the stylist, and contain a summary. Otherwise `409`.
- The chat must be `OPEN` (`409`). If two confirms arrive together, only one succeeds.
- Confirming uses 1 unit of the hourly prompt-search budget. If it's used up, `429` and the chat stays open.
- If the search queue is full: `503`, and the chat stays open.

### Deleting

Allowed in any state except `EXECUTING` (`409`). It removes the messages and searches too.

### Strikes

Each blocked message, and each request the stylist declines as off-topic, is a strike. 3 strikes within 24 hours pause the stylist for that account for 24 hours. `GET /stylist/status` returns when the pause ends, so the app can show a countdown; it isn't rate-limited and uses up nothing. Only the user id and the safety categories are logged, never the message text.

## Virtual try-on

- **Premium:** `PREMIUM` and `ADMIN` accounts can start renders. Every other account gets **one free render**, used only when it completes (a failed render gives it back); after that, starting a render is `403`. Viewing, the history and returned renders stay open to everyone. The role is checked at each submit, so a change by an admin applies at once.
- The outfit must exist (`404`) and contain at least one item (`400`).
- **No duplicate renders:** if the same outfit is already rendering for you, that request is returned. If it was rendered after your current front photo was uploaded, the finished result is returned. Neither counts against the rate limit.
- **Redo:** `"fresh": true` skips reusing a finished result and renders again, which counts against the rate limit. A render still in progress is returned as usual.
- **Quota:** `GET /tryon/quota` shows the renders left in the current hour and when the window resets. `freeTryonAvailable` says whether a standard account still has its free render. It never counts against a limit.
- **Order:** garments are rendered one after another: full body, bottom, top, outerwear, footwear, accessory. Tops, bottoms, full-body pieces and outerwear use FASHN `tryon-v1.6`; footwear and accessories use `tryon-max`.
- **Retries and timeouts:** each garment is retried once on a temporary error. A single step stops after 3 minutes, and the whole job after 15 minutes.
- **Stuck jobs:** a job with no progress for 20 minutes is marked `FAILED`. A render the server can't queue is `503` and marked `FAILED` at once. Every failure gives the free render back.
- **Ownership:** you can only see your own try-ons; another user's is `404`.
- **History** (`GET /tryon`) lists finished (`COMPLETE`) try-ons only. **Latest** (`GET /tryon/latest`) returns the render in progress, else the newest finished one newer than the current front photo, else `404`; it never starts a render or counts against the rate limit.

## Rate limits

| What | Limit | Counted per |
|---|---|---|
| Register, login, refresh | 20 per 15 minutes | IP address |
| Login | 10 per 15 minutes | Email address |
| Public outfit view and share pages (`/o/`), one shared budget | 60 per minute | IP address |
| Password change and account deletion (shared) | 5 per 15 minutes | User |
| Prompt search and stylist confirm (shared) | 200 per hour | User (`ADMIN`: unlimited) |
| Refine | 200 per hour | User (`ADMIN`: unlimited) |
| Feed reset | 20 per hour | User |
| Stylist messages | 60 per hour and 200 per day | User |
| New stylist chats | 10 per day | User |
| New try-on renders | 20 per hour | User |
| Free try-on | 1 per account | User (`PREMIUM` and `ADMIN`: none needed) |
| Synchronous feed top-ups | 60 per hour | User |

- Limits use fixed time windows. A refused request never counts against the limit.
- IP addresses and emails are hashed before they're used as rate-limit keys.
- Behind a reverse proxy, set `FORWARD_HEADERS_STRATEGY=native` so the IP address is the visitor's, read from the proxy's forwarded headers, and not the proxy's own. Production does.
- If Redis is unreachable, rate-limited requests are refused with `429` rather than allowed through. Reading the try-on quota (`GET /tryon/quota`) answers `503` instead.

## Admin jobs and the catalog audit

- **One at a time:** one active job (`QUEUED`, `RUNNING` or `CANCELLING`) per type, and the two embedding jobs never run together. A conflicting start or resume is `409`.
- **Queue:** 2 jobs run at once and 4 can wait; beyond that, starting is `503`.
- **Parameters:** each type accepts only its own (see [api.md](api.md#jobs)); any other is `400`. `limit` must be positive; `thresholds`, `minConfidence` and `maxScore` must be between 0 and 1.
- **Stalls and restarts:** a running job with no progress for 5 minutes, and every running or queued job when the app restarts, becomes `INTERRUPTED`. Only `INTERRUPTED` and `FAILED` jobs can be resumed; they continue where they stopped.
- **Errors:** a job keeps its last 20 item errors.
- **Models:** the chat and judge models can only be set to a model on their allow-list (`400` otherwise); a stored one that leaves the list falls back to the default, while the embedding model is always kept. The embedding model changes only by filling a shadow and activating it, which is `409` while the shadow is incomplete, its index isn't built, or an embedding job is running. Rollback has the same conditions.
- **Availability:** the audit, the wear profile and the two embedding jobs need `DEEPINFRA_API_KEY`; without it they are listed as unavailable, and starting or resuming them is `503`.
- **Audit:** the judge is `nace-ai/drex-max-v2` on DeepInfra, at most 16 questions per call and 52 options per question. A product whose judge call fails is counted as failed and stays unaudited, so resuming retries it. Judge calls are retried twice on `429`, `502`, `503` and `504`, honouring `Retry-After` up to 30 s.
- **Account refusals:** a `401`, `402` or `403` from DeepInfra (a bad key, an exhausted balance or spending limit) stops an audit or embedding job at once as `FAILED`, with DeepInfra's reason. Work already done is kept; resume after fixing the account.
- **Audit scope:** only described, live products with a garment role; the rest never appear in outfits.
- **Audited marker:** a product is audited once; saving its audit sets the marker, and later audits skip it unless re-auditing.
- **Review actions:** apply, retire and dismiss need an `OPEN` audit; revert needs `APPLIED`; reopen needs `RETIRED` or `DISMISSED`. Otherwise `409`. Applied values must already exist for that attribute in the catalog (`400`); any attribute of any open audit can be changed, and a value other than the judge's is recorded as manual.
- **Bulk retire:** retires only audits that are still `OPEN`, still `RETIRE` and at or below `maxScore` when their turn comes; the rest are skipped. Each product can be restored by reopening its audit.
- **Re-auditing** never redoes a product whose latest audit an admin applied, retired or dismissed.
- **Pinned values:** Kurtas, Kurtis, Kurta Sets, Sarees, Lehenga Choli, Salwar, Salwar and Dupatta, Churidar, Patiala, Dupatta and Nehru Jackets are always `usage` Ethnic. The audit never asks about it, applying another value is `400`, bulk apply skips it, and changing a product to one of these types sets it. `AUDIT_PIN_REPAIR` restores it where it was lost; with `dryRun` it only counts.
- **Wear profile:** `WEAR_PROFILE` covers only outfit-eligible products (audited, no open `RETIRE` finding, with a colour and an embedding). `mode` `NEW` does those with no profile, `RULES` re-applies the rules with no judge calls, and `ALL` redoes everything. Party and evening words (party, evening, festive, cocktail, wedding, reception) and the Party usage make a piece smart. A value set by hand (`MANUAL`, from the admin wear-facts screen) is never overwritten. Rules settle what they can; the judge answers the rest, at most 6 questions per product. An unusable answer fails the product, which stays pending. A product edited during the run is skipped. Changing a product's article type, usage or role clears its profile, so the next run redoes it.
- **Re-score and clean:** `OUTFIT_RESCORE` moves older outfits to score version 2, skipping those with an unprofiled piece. "Clean the feed" (`DROP_RETIRED_FEED_ENTRIES`) removes unseen feed entries whose outfit has a retired or unprofiled piece or breaks a rule. Run it after fixing facts by hand.
- **Users:** an admin can set an account to `USER` or `PREMIUM` only; `ADMIN` is `400`, and changing an `ADMIN` account or your own is `409`. Search pages hold at most 50 users.

## Security

- Every endpoint needs a valid access token, except register, login, refresh, `/public/**`, `/actuator/health`, the API docs and, for `GET` and `HEAD` only, the share pages (`/o/**`, `/share/**`, `/.well-known/assetlinks.json`).
- `/admin/**` and every other `/actuator` endpoint need the `ADMIN` role.
- Users can only reach their own profile, photos, chats and try-ons. Outfits are shared and visible to every signed-in user.
- **Cross-origin browser requests** are blocked unless the origin is listed in `CORS_ALLOWED_ORIGINS`; none is by default.
- **Response headers:** `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Referrer-Policy: no-referrer`, `Cache-Control: no-store`, and HSTS over HTTPS. Share pages send their own `Content-Security-Policy`, `Referrer-Policy: strict-origin-when-cross-origin` and, for an outfit, `Cache-Control: max-age=300, public`; their assets are cached for a day.
