# API reference

The interactive reference is at `/swagger-ui.html` when the app is running, and the OpenAPI spec is at `/v3/api-docs`. This page summarises every endpoint with its request and response shapes.

## Basics

- **Base path:** `/api/v1`
- **Format:** JSON in and out (`Content-Type: application/json`). Other content types get `415`.
- **Authentication:** send `Authorization: Bearer <accessToken>`. Only register, login, refresh, `/public/**` and the [share pages](#share-pages) work without a token. Endpoints under `/admin/**` need the `ADMIN` role.
- **Tokens:** access tokens last 15 minutes; refresh tokens last 7 days and can be used once. Each refresh returns a new pair.
- **Ids** are UUIDs. **Money** is a number in EUR. **Scores** are numbers between 0 and 1.
- **Product images** are the catalog's own external URLs, always returned over `https://`.
- **Timestamps** in response bodies are ISO-8601 instants in UTC, always with a `Z`, e.g. `2026-11-10T15:14:31.933373Z`.
- **Nullability:** response fields the spec marks nullable may be `null` (sent explicitly); every other response field is always present.
- **Correlation id:** every response has an `X-Correlation-Id` header. Send your own in the request to have it reused.

### Errors

Every error has the same shape:

```json
{
  "timestamp": "2026-11-10T15:03:11.922409576Z",
  "status": 400,
  "error": "Bad Request",
  "message": "Request validation failed",
  "path": "/api/v1/users/me/profile",
  "correlationId": "93eedb2a-e497-422d-b0ad-72de64deb890",
  "fieldErrors": { "averageBudgetPerOutfit": "must be greater than or equal to 0" }
}
```

`fieldErrors` is only present for body-validation errors. `code` is present only on errors a client handles specially; today that's `OUTFIT_RULE_VIOLATION` (a `422` on swap and add). For what each status code means and every rule that triggers it, see [rules-and-limits.md](rules-and-limits.md).

### Shared objects

**Outfit** (`OutfitResponse`), returned by every endpoint that returns outfits:

```json
{
  "outfitId": "a8ddfa81-6981-4e45-b172-35ebd17d126c",
  "compatibilityBreakdown": {
    "colorScore": 1.0,
    "layeringScore": 1.0,
    "structuredScore": 1.0,
    "embeddingScore": 0.7985,
    "finalScore": 0.8388
  },
  "totalPrice": 138.0,
  "items": [
    {
      "itemId": "102d7f6e-29aa-4a47-8c87-acb9b28c5cc2",
      "productId": "2843ca70-421d-4e19-ae27-9ebb83821426",
      "productDisplayName": "Mineral Women Turquoise Blue Top",
      "imageUrl": "https://assets.myntassets.com/v1/images/style/properties/....jpg",
      "basePrice": 25.0,
      "slot": "TOP",
      "removable": false,
      "available": true
    }
  ],
  "engagement": { "likeCount": 1, "likedByViewer": true, "savedByViewer": false }
}
```

`slot` is one of `TOP`, `BOTTOM`, `FULL_BODY`, `FOOTWEAR`, `OUTERWEAR`, `ACCESSORY`. `removable` is true only for `OUTERWEAR` and `ACCESSORY` items. `available` is false when the product has been retired from the catalog: the outfit still opens, but the piece can't be bought and won't appear in new outfits, alternatives or search results.

**Alternative** (`AlternativeCandidateResponse`): a product that could take a slot, with the outfit's score if it did:

```json
{
  "productId": "7635ee07-a092-46ae-a273-35db5ef63d91",
  "productDisplayName": "Jealous 21 Women Navy Blue Top",
  "imageUrl": "https://...",
  "basePrice": 30.0,
  "projectedBreakdown": { "colorScore": 1.0, "layeringScore": 1.0, "structuredScore": 1.0, "embeddingScore": 0.80, "finalScore": 0.84 }
}
```

**Token pair** (`AuthResponse`):

```json
{ "accessToken": "eyJ...", "refreshToken": "q3V...", "tokenType": "Bearer", "expiresIn": 900 }
```

`expiresIn` is the access token's lifetime in seconds.

---

## Authentication

### `POST /auth/register`
Public. Creates an account and returns the first token pair.

Request: `{ "email": "jane@example.com", "password": "at-least-8-chars" }`

Response `201`: token pair. `409` if the email is already registered.

### `POST /auth/login`
Public. Request: `{ "email": "jane@example.com", "password": "..." }`

Response `200`: token pair. `401` for a wrong email or password.

### `POST /auth/refresh`
Public. Request: `{ "refreshToken": "q3V..." }`

Response `200`: a new token pair; the old refresh token stops working. `401` if the token is unknown, expired or already used. Reusing an already-used token signs the user out everywhere.

### `POST /auth/logout`
Needs a Bearer token. Request: `{ "refreshToken": "q3V..." }`

Response `204`. Revokes that refresh token.

## Account and profile

### `GET /users/me`
Response `200`: who the caller is, and how far onboarding has got, so an app can choose between onboarding and the feed at launch.

```json
{
  "id": "6f1c1c1e-2b0e-4a43-9d53-0b8f3a3c2f10",
  "email": "jane@example.com",
  "role": "USER",
  "displayName": "Jane",
  "createdAt": "2026-11-10T13:02:44.118204Z",
  "onboarding": { "profileComplete": true, "stylesChosen": true, "frontPhotoUploaded": false },
  "avatar": { "url": "https://...", "updatedAt": "2026-12-06T10:15:02Z" }
}
```

`profileComplete` is true once `sex` is set (an empty budget is a valid "no limit" choice, so budget doesn't count). `stylesChosen` is true once at least one style tag is chosen. `frontPhotoUploaded` is true once a `FRONT` photo is confirmed. `displayName` is `null` until set. `avatar` is `null` until a [profile picture](#profile-picture) is confirmed; its `url` is valid for 15 minutes, and `updatedAt` changes with every new picture.

### `DELETE /users/me`
Request: `{ "password": "..." }`

Response `204`. Permanently deletes the account and everything it owns: profile, profile picture, photos, style preferences, sessions, feed, likes and saves, try-ons, stylist chats and prompt-search history. The body photos and try-on images are removed from storage too. Outfits are shared, so they stay. A wrong password is `400`, not `401`.

### `POST /users/me/password`
Request: `{ "currentPassword": "...", "newPassword": "..." }`

Response `200`: a fresh token pair for this device. Every other session's refresh token stops working. A wrong current password is `400`, not `401`.

### `GET /users/me/profile`
Response `200`:

```json
{
  "displayName": "Jane",
  "birthDate": "1995-05-05",
  "sex": "FEMALE",
  "heightCm": 168,
  "weightKg": null,
  "footLengthCm": null,
  "averageBudgetPerOutfit": 150.0,
  "currency": "EUR",
  "styleTags": [ { "id": "f8958d26-379e-474e-897b-62eac3ba20bc", "name": "minimalist" } ],
  "matchCurrentSeason": true,
  "feedCleared": null
}
```
`matchCurrentSeason` (default `true`): the feed's starting pieces follow the month's warmth. Winter (December–February) is medium or heavy, summer (June–August) is light, and spring and autumn are light or medium. `feedCleared` is `null` except in a `PUT` response.

### `PUT /users/me/profile`
Partial update: fields you leave out stay as they are. Body: any of `displayName`, `birthDate`, `sex` (`MALE`, `FEMALE`, `OTHER`), `heightCm`, `weightKg`, `footLengthCm`, `averageBudgetPerOutfit`, `currency`, `matchCurrentSeason`.

Changing `matchCurrentSeason` or `averageBudgetPerOutfit` (set or cleared) deletes the user's unseen feed entries and starts building a new batch in the background, so the feed starts again under the new setting. A budget change does this only once onboarding is complete (sex and styles set). It uses the same hourly budget as `POST /feed/reset`. The response's `feedCleared` is `true` when the feed was cleared. It is `false` when the setting is saved but the budget is spent, in which case it applies from the next refill.

To remove a stored value, list it in `clear`: `{ "clear": ["averageBudgetPerOutfit", "heightCm"] }`. Clearable: `averageBudgetPerOutfit` (a cleared budget means no limit), `heightCm`, `weightKg`, `footLengthCm`, `birthDate`. `displayName`, `sex` and `currency` can't be cleared. Sending `null` for a field doesn't clear it. A field that is both cleared and given a value is `400` with a `fieldErrors` entry for it, and nothing is saved; an unknown `clear` value is `400` too.

Response `200`: the updated profile, same shape as `GET`.

### `PUT /users/me/style-preferences`
Replaces the whole set. Request: `{ "styleTagIds": ["f8958d26-...", "8971a2ea-..."] }`

Response `200`: the resulting list of `{ "id", "name" }`. `400` if an id is unknown.

Saving a set for the first time (the end of onboarding) starts building the feed in the background. Changing an existing set clears the unseen feed and rebuilds it, as for the budget, within the reset budget. Saving the same set does nothing. The response doesn't say whether the feed was cleared; treat a changed set as a feed restart.

### `GET /style-tags`
Response `200`: every style tag, `[{ "id": "...", "name": "minimalist" }, ...]`.

## Body photos

The photo bytes go straight to object storage, not through the API.

### `POST /users/me/photos/upload-url`
Request: `{ "photoType": "FRONT" }` (`FRONT` or `BACK`)

Response `200`: `{ "uploadUrl": "https://...", "expiresAt": "2026-11-10T16:29:43Z" }`

Upload the JPEG with `PUT <uploadUrl>` and `Content-Type: image/jpeg` within 15 minutes.

### `POST /users/me/photos/confirm`
Request: `{ "photoType": "FRONT" }`

Response `200`: `{ "photoType": "FRONT", "downloadUrl": "https://..." }`. `400` if nothing was uploaded.

### `GET /users/me/photos`
Response `200`: `[{ "photoType": "FRONT", "downloadUrl": "https://..." }]`. Download URLs are valid for 15 minutes.

## Profile picture

Like body photos, the picture goes straight to object storage. The app crops it to a square JPEG first.

### `POST /users/me/avatar/upload-url`
Response `200`: `{ "uploadUrl": "https://...", "expiresAt": "2026-12-06T10:29:43Z" }`. Upload the JPEG with `PUT <uploadUrl>` and `Content-Type: image/jpeg` within 15 minutes.

### `POST /users/me/avatar/confirm`
Response `200`: `{ "url": "https://...", "updatedAt": "2026-12-06T10:15:02Z" }`. `400` if nothing was uploaded. A new upload replaces the old picture.

### `DELETE /users/me/avatar`
Response `204`. Removes the picture; calling it again is harmless.

## Feed

### `GET /feed?cursor=<cursor>`
Returns 20 outfits per page. Omit `cursor` for the first page, then pass the previous response's `nextCursor`. The feed is a queue: outfits added while you scroll come after the ones already waiting, so nothing is skipped. When fewer than a page is waiting, more is generated on the spot first, which takes a few seconds. If nothing is waiting but a background build is running (after onboarding or a preference change), the request waits for it, up to 10 seconds. If it is still empty after that, the request serves popular outfits.

Each batch mixes three kinds of outfit, spread evenly, 6 : 3 : 1 by default. `source` says which:
- `FOR_YOU`: built for the user's profile and styles.
- `NEW_STYLES`: the same gender, budget and season, but started from style tags the user didn't pick.
- `LIKED_BY_OTHERS`: outfits with at least 2 likes in the last 30 days, of any gender. Each piece is within the user's budget ceiling, and the outfit still passes the outfit rules; the user hasn't liked or been shown it.

When a kind can't fill its share, `FOR_YOU` fills the rest. A cursor the server can't read is treated as no cursor.

Response `200`:

```json
{
  "items": [
    {
      "outfitId": "...",
      "compatibilityBreakdown": { "colorScore": 1.0, "layeringScore": 1.0, "structuredScore": 1.0, "embeddingScore": 0.79, "finalScore": 0.83 },
      "rankScore": 0.8891,
      "totalPrice": 138.0,
      "items": [ { "itemId": "...", "productId": "...", "productDisplayName": "...", "imageUrl": "...", "basePrice": 25.0, "slot": "TOP", "removable": false, "available": true } ],
      "engagement": { "likeCount": 0, "likedByViewer": false, "savedByViewer": false },
      "source": "FOR_YOU"
    }
  ],
  "nextCursor": "MC43NTY4OmFjYmRhN2RlLWI5NTctNDYyNy1hNDE5LWY3MWVlNzAyNmNlMg"
}
```

`nextCursor` is `null` only when the page is empty: nothing more could be produced right now. Ask again later without a cursor. A page shorter than 20 still has a cursor. An outfit is never shown to the same user twice.

### `POST /feed/reset`
Discards the outfits the user hasn't seen yet; the next `GET /feed` builds a new batch. Changing the budget, the style tags or the season setting does this on its own (see the profile endpoints). Response `204`.

## Products

### `GET /products/{productId}`
Response `200`: one product with everything the catalog knows about it. `404` for an unknown id.

```json
{
  "productId": "2843ca70-421d-4e19-ae27-9ebb83821426",
  "productDisplayName": "Mineral Women Turquoise Blue Top",
  "imageUrl": "https://assets.myntassets.com/v1/images/style/properties/....jpg",
  "basePrice": 25.0,
  "currency": "EUR",
  "garmentRole": "TOP",
  "articleType": "Tops",
  "gender": "Women",
  "baseColour": "Turquoise Blue",
  "primaryColor": "turquoise",
  "secondaryColor": null,
  "fit": "regular",
  "silhouette": "straight",
  "pattern": "solid",
  "materialGuess": "cotton",
  "formality": "casual",
  "occasion": "everyday",
  "season": "Summer",
  "usage": "Casual",
  "description": "A relaxed turquoise cotton top...",
  "styleTags": [ { "id": "f8958d26-379e-474e-897b-62eac3ba20bc", "name": "casual" } ],
  "available": true,
  "warmth": "LIGHT", "formalityLevel": "CASUAL", "tradition": "WESTERN", "patternLevel": "PLAIN", "layerType": "UNDERLAYER", "garmentLength": null
}
```

`available` is false for a retired product (see [Outfit](#shared-objects)). The last six fields are the product's **wear profile**, each `null` until the wear-profile job has run on it: `warmth` (`LIGHT`, `MEDIUM`, `HEAVY`, `ANY`), `formalityLevel` (`ACTIVE`, `CASUAL`, `SMART`, `FORMAL`), `tradition` (`WESTERN`, `ETHNIC`, `UNIVERSAL`), `patternLevel` (`PLAIN`, `SUBTLE`, `BOLD`), `layerType` (tops `UNDERLAYER`, `COLLARED`, `BULKY`; outerwear `OPEN`, `VEST`, `HOODED`, `COAT`) and `garmentLength` (`SHORT`, `KNEE`, `LONG`, for bottoms and full-body pieces).

## Outfits

### `GET /outfits/{outfitId}`
Response `200`: an outfit.

### `GET /public/outfits/{outfitId}`
Public, for shared links. Response `200`:

```json
{
  "outfitId": "...",
  "totalPrice": 138.0,
  "likeCount": 1,
  "items": [ { "productId": "...", "productDisplayName": "...", "imageUrl": "...", "basePrice": 25.0, "slot": "TOP", "available": true } ]
}
```

## Prompt search

### `POST /outfits/prompt`
Request: `{ "prompt": "black jeans, white sneakers and a denim jacket for the weekend", "matchProfile": true }`

`matchProfile` defaults to `true`, which uses the user's own sex and budget. With `false`, the AI reads who the outfit is for and the budget from the prompt itself ("a dress for my sister, around 80 euros").

Response `200`, about 10–20 seconds:
```json
{ "outfits": [ /* up to 50 OutfitResponse, best first */ ], "fallback": false, "relaxedRules": [] }
```
- `relaxedRules`: `WARMTH` and/or `FORMALITY` when the prompt explicitly asked to mix them ("shorts with a blazer", "a summer dress with a wool coat"). Those outfits may then break that rule; every other compatibility rule still holds. It's empty for fallback answers.
- `fallback: false`: the outfits follow the prompt.
- `fallback: true`: the prompt couldn't be used as asked (off-topic, nonsense, unsafe, or nothing matched it), so these are general outfits, or outfits matched to the prompt's own words. Show them with a short note that they are suggestions rather than an exact match.

An unusable or unsafe prompt is never an error: it gets `fallback: true`. `502` only when not even a fallback search finds a single outfit, or something unexpected breaks. Every request uses 1 unit of the hourly budget, whichever path answered it.

### `POST /outfits/{outfitId}/items/{itemId}/refine`
Finds replacements for one item from a description. Request: `{ "prompt": "something in dark green" }`

Response `200`: up to 20 alternatives, best first. Nothing changes until you swap one in.

### `POST /outfits/{outfitId}/slots/{role}/refine`
The same as the previous endpoint, for an empty `OUTERWEAR` or `ACCESSORY` slot. Commit a result with the matching `/add` endpoint.

## Outfit editing

Edits never change an outfit; each one returns a new (or existing identical) outfit with its own `outfitId`.

### `GET /outfits/{outfitId}/rails`
Everything an outfit page needs in one call: one rail per garment, head to toe, each with its best alternatives. Empty `OUTERWEAR` and `ACCESSORY` slots get a rail too, with `current` and `itemId` set to `null`.

Response `200`:

```json
{
  "outfitId": "...",
  "rails": [
    {
      "role": "OUTERWEAR",
      "itemId": null,
      "current": null,
      "removable": false,
      "alternatives": [ /* alternatives */ ]
    },
    {
      "role": "TOP",
      "itemId": "102d7f6e-29aa-4a47-8c87-acb9b28c5cc2",
      "current": { "itemId": "...", "productId": "...", "productDisplayName": "...", "imageUrl": "...", "basePrice": 25.0, "slot": "TOP", "removable": false },
      "removable": false,
      "alternatives": [ /* alternatives */ ]
    }
  ]
}
```

Rails come in the order `OUTERWEAR`, `TOP` or `FULL_BODY`, `BOTTOM`, `FOOTWEAR`, `ACCESSORY`. Each has up to 8 alternatives, ranked the same way as the endpoints below; use those for the longer list.

### `GET /outfits/{outfitId}/items/{itemId}/alternatives`
Response `200`: up to 20 alternatives of the same article type that keep the outfit within the compatibility rules, ranked by how well they fit the rest of the outfit.

### `POST /outfits/{outfitId}/items/{itemId}/swap`
Request: `{ "productId": "..." }`. The product must have the same garment role as the item.

Response `200`: the new outfit. `422` with `code: "OUTFIT_RULE_VIOLATION"` ("This piece doesn't go with the rest of the outfit") when the result would break a compatibility rule.

### `POST /outfits/{outfitId}/items/{itemId}/remove`
No body. Only `OUTERWEAR` and `ACCESSORY` items can be removed. Response `200`: the new outfit.

### `GET /outfits/{outfitId}/slots/{role}/alternatives`
`role` is `OUTERWEAR` or `ACCESSORY` (uppercase), and the slot must be empty. Response `200`: up to 20 alternatives.

### `POST /outfits/{outfitId}/slots/{role}/add`
Request: `{ "productId": "..." }`. Response `200`: the new outfit. `409` if the slot is already filled. `422` `OUTFIT_RULE_VIOLATION` when the result would break a compatibility rule.

## Likes and saves

### `POST` and `DELETE /outfits/{outfitId}/like`; `POST` and `DELETE /outfits/{outfitId}/save`
No body. Calling them twice does no harm. Response `200`:

```json
{ "active": true, "engagement": { "likeCount": 2, "likedByViewer": true, "savedByViewer": false } }
```

### `GET /outfits/saved?page=0&size=20`
Response `200`:

```json
{ "items": [ /* outfits */ ], "page": 0, "size": 20, "totalElements": 1, "totalPages": 1 }
```

Most recently saved first. `size` is capped at 100.

### `GET /outfits/liked?page=0&size=20`
The same shape as `/outfits/saved`, for liked outfits, most recently liked first.

### `GET /outfits/interactions/mine?type=LIKE`
`type` is `LIKE` or `SAVE`. Response `200`: every outfit id the user has liked or saved, as a JSON array of UUIDs, so an app can show heart and bookmark state.

## Stylist chat

The stylist asks questions until it knows what you want, then shows a summary. Confirming the summary runs an outfit search in the background and closes the chat.

**Message** (`MessageResponse`):

```json
{
  "messageId": "...",
  "sequence": 1,
  "role": "ASSISTANT",
  "content": "Who is the outfit for, and what's your budget?",
  "proposal": null,
  "createdAt": "2026-11-10T13:28:12.037557Z"
}
```

On a summary, `proposal` is `{ "title": "Elegant baptism outfit", "summary": "An elegant men's outfit in light colours..." }`.

**Turn** (`TurnResponse`), returned by the three chat endpoints below:

```json
{
  "conversationId": "...",
  "status": "OPEN",
  "userTurnsRemaining": 14,
  "userMessage": { /* message */ },
  "assistantMessage": { /* message */ }
}
```

`userMessage` is `null` when you ask for the summary without sending a message.

### `POST /stylist/conversations`
Request: `{ "message": "I need an outfit for a summer wedding" }`. Response `201`: a turn.

### `POST /stylist/conversations/{conversationId}/messages`
Request: `{ "content": "For me, budget around 150 euros" }`. Response `200`: a turn.

### `POST /stylist/conversations/{conversationId}/proposal`
No body. Asks the stylist for the summary now. Response `200`: a turn.

### `POST /stylist/conversations/{conversationId}/confirm`
Request: `{ "messageId": "<id of the latest summary message>" }`

Response `202`:

```json
{ "conversationId": "...", "title": "Romantic wedding outfit", "status": "EXECUTING", "createdAt": "...", "updatedAt": "..." }
```

Poll the results endpoint until `status` is `COMPLETE` or `FAILED`.

### `GET /stylist/conversations/{conversationId}/results`
Response `200`:

```json
{
  "conversationId": "...",
  "status": "COMPLETE",
  "searches": [
    {
      "searchId": "...",
      "position": 0,
      "title": "Romantic wedding outfit",
      "matchProfile": true,
      "status": "SUCCEEDED",
      "errorMessage": null,
      "queryId": "...",
      "outfits": [ /* outfits */ ]
    }
  ]
}
```

### `GET /stylist/conversations?page=0&size=20`
Response `200`: `{ "items": [ { "conversationId", "title", "status", "createdAt", "updatedAt" } ], "page", "size", "totalElements", "totalPages" }`, most recently active first.

### `GET /stylist/conversations/{conversationId}`
Response `200`:

```json
{
  "conversationId": "...",
  "title": "...",
  "status": "OPEN",
  "userTurnsRemaining": 13,
  "messages": [ /* messages, oldest first */ ],
  "createdAt": "...",
  "updatedAt": "...",
  "completedAt": null
}
```

### `DELETE /stylist/conversations/{conversationId}`
Response `204`. `409` while its search is running.

### `GET /stylist/status`
Response `200`: `{ "pausedUntil": "2026-11-11T13:28:12Z" }` while the stylist is paused for the account after repeated strikes (see `rules-and-limits.md`), otherwise `pausedUntil` is `null`. It isn't rate-limited and uses up nothing. `503` if the rate limiter is unavailable.

## Virtual try-on

**Try-on status** (`TryonStatusResponse`):

```json
{
  "id": "...",
  "status": "PROCESSING",
  "resultImageUrl": null,
  "errorMessage": null,
  "totalSteps": 4,
  "completedSteps": 1,
  "currentProductId": "7635ee07-a092-46ae-a273-35db5ef63d91"
}
```

`totalSteps` is the number of garments being rendered and `completedSteps` how many are done. While `PROCESSING`, `currentProductId` is the garment being fitted now; otherwise it is `null`.

### `POST /tryon`
Request: `{ "outfitId": "...", "fresh": true }`. `fresh` is optional (default `false`). The user needs a front body photo; without one the job ends `FAILED`.

**Who can render:** `PREMIUM` and `ADMIN` accounts. Every other account gets **one free render**; it counts only once the render completes, and a failed render gives it back. After that, a new render is `403` "Virtual try-on is a Premium feature, and the free try-on on this account is used". Getting an in-flight or still-valid render back (below) is always allowed and free. An admin grants Premium in the console; it applies at once.

Response `202`: a try-on status, starting at `PENDING`.

If the same outfit is already rendering, or was rendered after your current front photo was uploaded, you get that request back instead of a new render. With `"fresh": true` (redo), a request still rendering is returned as before, but a finished one is not reused: a new render starts and counts against the rate limit. The older result stays in the history. `503` "The try-on queue is full - try again shortly" when the server can't take more renders right now.

### `GET /tryon/quota`
Response `200`: how many new renders you have left this hour.

```json
{ "limit": 20, "remaining": 17, "resetsAt": "2026-12-02T10:41:07Z", "freeTryonAvailable": false }
```

`resetsAt` is when the current hour's window ends; it is `null` when you haven't started a render in the window (then `remaining` equals `limit`). `freeTryonAvailable` is `true` only for a standard account that still has its free render. This call never counts against any limit. `503` when the rate limiter is unavailable.

### `GET /tryon/{requestId}`
Response `200`: a try-on status. `status` goes `PENDING` → `PROCESSING` → `COMPLETE` or `FAILED`. On `COMPLETE`, `resultImageUrl` is a download link valid for 15 minutes; on `FAILED`, `errorMessage` says why.

### `GET /tryon/latest?outfitId=<outfitId>`
Response `200`: the try-on to show for an outfit without starting one: the render in progress if there is one, otherwise the newest finished render that is still valid for your current front photo. `404` if there is neither. Unlike `POST /tryon`, this never counts against the rate limit.

### `GET /tryon?page=0&size=20`
Response `200`: your finished try-ons, newest first.

```json
{
  "items": [
    {
      "id": "...",
      "outfitId": "...",
      "status": "COMPLETE",
      "resultImageUrl": "https://...",
      "createdAt": "2026-11-10T14:02:10.551203Z",
      "completedAt": "2026-11-10T14:05:47.120394Z"
    }
  ],
  "page": 0,
  "size": 20,
  "totalElements": 1,
  "totalPages": 1
}
```

Each `resultImageUrl` is a fresh download link valid for 15 minutes. `size` is capped at 100.

## Share pages

Outside `/api/v1`, not part of the OpenAPI spec, public, and `GET` or `HEAD` only (link-preview crawlers often send `HEAD` first).

### `GET /o/{outfitId}`
The landing page behind a shared link: server-rendered HTML without JavaScript, showing the outfit's pieces and prices, the total and the like count, with Open Graph tags for link previews. A retired piece is marked as no longer available. Android browsers also get an "Open in Sewlect" button, so the response varies by `User-Agent`. It is cached for 5 minutes.

An unknown or malformed id is `404`, too many requests `429` and an unexpected failure `500`, each as an HTML page. Its fonts, stylesheet and icon are served under `/share/`.

### `GET /.well-known/assetlinks.json`
Android App Links verification. Response `200`:

```json
[ { "relation": ["delegate_permission/common.handle_all_urls"],
    "target": { "namespace": "android_app", "package_name": "com.sewlect.app", "sha256_cert_fingerprints": ["..."] } } ]
```

`404` while no fingerprint is configured.

### Settings
| Variable | Meaning | Default |
|---|---|---|
| `SHARE_BASE_URL` | Public origin used in the page's canonical and preview links; set it behind a proxy | the request's origin |
| `SHARE_STORE_URL` | Where "Get the app" leads; the button is hidden when empty | empty |
| `SHARE_ANDROID_PACKAGE_NAME` | Android application id | `com.sewlect.app` |
| `SHARE_ANDROID_SHA256_FINGERPRINTS` | Comma-separated signing certificate fingerprints | empty |

## Admin

Everything under `/admin` needs the `ADMIN` role (`403` otherwise) and is written to the security audit log. The app's admin console uses these endpoints.

### Overview

#### `GET /admin/overview`
Response `200`: one screen's worth of state.

```json
{
  "catalog": { "products": 44424, "enriched": 44410, "embedded": 44410, "missingEmbedding": 0, "retired": 12, "audited": 500, "auditable": 44398, "wearProfiled": 1200, "wearProfilable": 38600, "openAuditsByVerdict": { "RETIRE": 4, "FIX": 61, "REVIEW": 23 } },
  "feed": { "popularOutfits": 37, "popularityRefreshedAt": "2026-12-19T14:05:00Z" },
  "models": { "...": "as GET /admin/models" },
  "jobs": [ { "...": "active jobs, as GET /admin/jobs/{id}" } ],
  "health": { "redisUp": true, "databaseSizeBytes": 812345344 }
}
```

`auditable` counts described products that aren't retired and have a garment role (only those can appear in outfits); `audited` counts those of them with an audited marker, so the app can show "audited X of Y". `wearProfilable` counts the outfit-eligible ones (also audited, with no open `RETIRE` finding, a colour and an embedding), and `wearProfiled` those with a wear profile. Only profiled, outfit-eligible products appear in generated outfits. `feed.popularOutfits` counts outfits with at least 2 likes in the last 30 days, and `popularityRefreshedAt` is the last time likes were counted (every 10 minutes, and at startup), or `null` before the first count.

### Jobs

Long operations run as background jobs. Only one job of each type runs at a time, and jobs that write the same data (the two embedding jobs) never run together; starting a conflicting job is `409`.

| Type | What it does | Parameters |
|---|---|---|
| `EMBED_MISSING` | Embeds every described product that has no vector | `limit` |
| `REEMBED_ALL` | Re-embeds every product. With the active model it rewrites the live vectors; with another model from the allow-list it fills the shadow column and builds its index, ready to [activate](#models) | `model` |
| `CATALOG_AUDIT` | Checks products' attributes against their descriptions with the judge, a decision model on DeepInfra (see [Catalog audit](#catalog-audit)) | `limit`, `thresholds`, `reaudit` |
| `AUDIT_BULK_APPLY` | Applies every open `FIX` audit whose suggestions all reach `minConfidence` | `minConfidence` (0–1) |
| `AUDIT_BULK_RETIRE` | Retires the product of every open `RETIRE` audit whose `single_item` score is at or below `maxScore`, oldest first; summary `retired` and `skipped` | `maxScore` (0–1) |
| `AUDIT_PIN_REPAIR` | Puts back the pinned `usage` (Ethnic) on every traditional piece that lost it (kurtas, sarees, salwars and the like): undoes the applied audit changes that moved it, sets dataset-only mistakes, and removes the suggestions to change it from open audits, dismissing those left with nothing to review. Summary `productsRestored`, `appliedRowsTrimmed`, `appliedRowsDismissed`, `openRowsTrimmed`, `openRowsDismissed` | `dryRun` (counts only) |
| `WEAR_PROFILE` | Fills each product's wear profile (see [`GET /products/{productId}`](#get-productsproductid)): rules first, the judge for what they leave open. Covers only outfit-eligible products (audited, no open `RETIRE` finding, with a colour and an embedding). `mode` `NEW` (default) does unprofiled products; `RULES` re-applies the rules to profiled ones with no judge calls, overwriting only rule and keyword values, and adds `changed` to the summary; `ALL` profiles everything again. Values set by hand are never overwritten. Summary `profiled`, `skipped`, `judgeCalls`, `inputTokens`, `outputTokens`, `bySource.<attribute>.<rule|keyword|judge>` | `limit`, `mode` |
| `OUTFIT_RESCORE` | Re-scores outfits saved before the current score version. Outfits with a piece that has no wear profile are skipped. Summary `rescored`, `skipped` | none |
| `CLEAR_OUTFIT_CACHE` | Empties the cached outfit views | none |
| `DROP_RETIRED_FEED_ENTRIES` | Cleans the feed: removes unseen feed entries whose outfit has a retired piece, a piece without a wear profile, or breaks a compatibility rule. Seen entries, likes and saves stay. Summary `dropped`, `droppedRetired`, `droppedUnprofiled`, `droppedRuleBreaking` | none |

#### `GET /admin/jobs/types`
Response `200`: `[{ "type": "CATALOG_AUDIT", "labelKey": "admin.job.catalogAudit", "conflictGroup": "CATALOG_AUDIT", "parameters": ["limit", "reaudit", "thresholds"], "available": true, "unavailableReason": null }, ...]`

`available` is `false`, with `unavailableReason` `PROVIDER_NOT_CONFIGURED`, when the job's AI provider has no key (`DEEPINFRA_API_KEY`): the audit, the wear profile and the two embedding jobs. Starting or resuming such a job is then `503`.

#### `POST /admin/jobs`
Request: `{ "type": "CATALOG_AUDIT", "limit": 500, "thresholds": { "GENDER": 0.4 }, "reaudit": false }`. Send only the parameters the type accepts; any other is `400`. `thresholds` keys are the check names (`SINGLE_ITEM`, `NAME`, `GENDER`, `ARTICLE_TYPE`, `BASE_COLOUR`, `USAGE`), the same keys an audit's `scores` and `thresholds` use, each 0–1; any other key is `400`.

Response `201`: the job. `409` when a conflicting job is active, `503` when the job queue is full or the job type is unavailable (see `GET /admin/jobs/types`).

```json
{
  "id": "...", "type": "CATALOG_AUDIT", "conflictGroup": "CATALOG_AUDIT", "status": "RUNNING",
  "parameters": { "limit": 500 }, "total": 500, "processed": 120, "failed": 1, "attempt": 1,
  "startedBy": "...", "cancelRequested": false,
  "recentErrors": [ { "subjectId": "...", "message": "The judge returned HTTP 500: Internal Server Error", "occurredAt": "2026-12-06T10:16:40Z" } ],
  "summary": { "FIX": 14, "REVIEW": 6, "OK": 99, "RETIRE": 1, "inputTokens": 98012, "outputTokens": 1210 },
  "errorMessage": null,
  "createdAt": "2026-12-06T10:15:00Z", "startedAt": "2026-12-06T10:15:01Z", "lastProgressAt": "2026-12-06T10:17:12Z", "finishedAt": null,
  "itemsPerMinute": 55.2, "estimatedFinishAt": "2026-12-06T10:24:05Z"
}
```

`status` is `QUEUED`, `RUNNING`, `CANCELLING`, `SUCCEEDED`, `FAILED`, `CANCELLED` or `INTERRUPTED`. A job is `INTERRUPTED` when the app restarts while it runs, or when it makes no progress for 5 minutes. `itemsPerMinute` and `estimatedFinishAt` cover the current attempt and are `null` until there is progress.

When the AI provider refuses the account (`401`, `402` or `403`, for example an exhausted balance or spending limit), an audit or embedding job stops at once as `FAILED`. Its `errorMessage` reads `DeepInfra refused the call (402): {the provider's reason}. Fix the account, then resume the job.` Work already done is kept, and resuming continues from there.

#### `GET /admin/jobs?status=&type=&page=0&size=20`
Response `200`: `{ "items": [job, ...], "page": 0, "size": 20, "totalElements": 31, "totalPages": 2 }`, newest first. `type` filters by job type and can be repeated (`?type=EMBED_MISSING&type=REEMBED_ALL`); an unknown type is `400`.

#### `GET /admin/jobs/{id}`
Response `200`: the job. Poll it to follow progress.

#### `POST /admin/jobs/{id}/cancel`
Response `200`: the job. A running job stops after its current chunk (`CANCELLING`, then `CANCELLED`); a queued or interrupted one is cancelled at once. `409` for a finished job.

#### `POST /admin/jobs/{id}/resume`
Response `200`: the job, queued again with `attempt` increased; it continues where it stopped. Only `INTERRUPTED` and `FAILED` jobs can be resumed (`409` otherwise, or when a conflicting job is active).

### Models

#### `GET /admin/models`
Response `200`:

```json
{
  "roles": [
    { "role": "CHAT", "activeModel": "openai/gpt-oss-120b", "selectable": true, "allowedModels": ["openai/gpt-oss-120b", "openai/gpt-oss-20b"] },
    { "role": "CLASSIFIER", "activeModel": "nace-ai/drex-max-v2", "selectable": true, "allowedModels": ["nace-ai/drex-max-v2"] },
    { "role": "EMBEDDING", "activeModel": "Qwen/Qwen3-Embedding-4B", "selectable": false, "allowedModels": ["Qwen/Qwen3-Embedding-4B", "Qwen/Qwen3-Embedding-8B"] }
  ],
  "guardModel": "meta-llama/Llama-Guard-4-12B",
  "shadow": { "model": "Qwen/Qwen3-Embedding-8B", "previousActive": false, "filled": 20311, "total": 44410, "indexReady": false, "complete": false }
}
```

`shadow.model` is `null` when there is no shadow. If a stored chat or judge model is no longer on its allow-list, the default is used instead; the embedding model is always kept, because the live vectors use it.

#### `PUT /admin/models/{role}`
Request: `{ "model": "openai/gpt-oss-20b" }`. Only `CHAT` and `CLASSIFIER` can be set here, and only to a model in their allow-list (`400` otherwise). Takes effect at once. Response `200`: the models.

#### `POST /admin/models/embedding/activate`
Makes the filled shadow model live, keeping the previous model's vectors as the shadow. `409` while the shadow is incomplete, its index isn't built, or an embedding job is running. Response `200`: the models.

#### `POST /admin/models/embedding/rollback`
Swaps back to the previous model after an activation, under the same conditions. Response `200`: the models.

#### `DELETE /admin/models/embedding/shadow`
Clears the shadow vectors, index and model. Response `200`: the models.

### Catalog audit

The `CATALOG_AUDIT` job asks the judge, the decision model `nace-ai/drex-max-v2` on DeepInfra, two things about each product, using the description written by the vision model:
1. **Scores:** the probability that each current value is right: `single_item` (the description is one garment, footwear or accessory worn as part of an outfit: underwear, nightwear, cosmetics, fragrance, unworn items and sets fail it), `name`, `gender`, `article_type`, `base_colour` and `usage`.
2. **Suggestions:** for each attribute that scores below its threshold (default 0.5) or is missing, the judge picks a value from that attribute's existing values in the catalog (at most 52, the most frequent), reading the description and, unless it is choosing the article type, the article type. Each `usage` value comes with a definition.

Some values are **pinned**: Kurtas, Kurtis, Kurta Sets, Sarees, Lehenga Choli, Salwar, Salwar and Dupatta, Churidar, Patiala, Dupatta and Nehru Jackets are always `usage` Ethnic. The audit never asks about a pinned value, applying another value is `400`, and bulk apply skips it.

The **verdict** is `RETIRE` when `single_item` is low, else `FIX` when a suggestion differs from the current value, else `REVIEW` when any check is low, else `OK` (stored as already dismissed). The **score** is the lowest probability; the queue shows the worst first.

Saving a product's audit sets its audited marker (`auditedAt` on the product snapshot). The job covers only described, live products with a garment role; products without a role never appear in outfits, so they aren't audited. By default it covers those without the marker. With `"reaudit": true` it also redoes products whose latest audit is still open or was an automatic `OK`; anything an admin applied, retired or dismissed is never redone.

#### `GET /admin/catalog/audits?status=OPEN&verdict=&role=&page=0&size=20`
Response `200`: `{ "items": [audit, ...], "page": 0, "size": 20, "totalElements": 88, "totalPages": 5 }`. `status` defaults to `OPEN`; `role` filters by garment role.

```json
{
  "auditId": "...", "jobId": "...",
  "product": { "productId": "...", "name": "Puma Men Black Shoes", "imageUrl": "https://...", "description": "...", "basePrice": 60.0, "currency": "EUR", "garmentRole": "FOOTWEAR", "retired": false, "gender": "Men", "articleType": "Casual Shoes", "baseColour": "White", "usage": "Casual", "auditedAt": "2026-12-06T10:15:30Z" },
  "classifierModel": "nace-ai/drex-max-v2",
  "verdict": "FIX", "reviewStatus": "OPEN", "score": 0.0412,
  "scores": { "SINGLE_ITEM": 0.98, "NAME": 0.91, "GENDER": 0.88, "ARTICLE_TYPE": 0.93, "BASE_COLOUR": 0.0412, "USAGE": 0.77 },
  "thresholds": { "SINGLE_ITEM": 0.5, "NAME": 0.5, "GENDER": 0.5, "ARTICLE_TYPE": 0.5, "BASE_COLOUR": 0.5, "USAGE": 0.5 },
  "suggestions": [ { "attribute": "BASE_COLOUR", "current": "White", "suggested": "Black", "confidence": 0.94, "currentProbability": 0.01, "differsFromCurrent": true, "top": [ { "value": "Black", "probability": 0.94 } ] } ],
  "appliedChanges": [],
  "reviewedAt": null, "createdAt": "2026-12-06T10:15:30Z"
}
```

#### `GET /admin/catalog/audits/{id}`
Response `200`: one audit.

#### `GET /admin/catalog/vocabulary/{attribute}`
`attribute` is `GENDER`, `ARTICLE_TYPE`, `BASE_COLOUR` or `USAGE`. Response `200`: `{ "attribute": "BASE_COLOUR", "values": [ { "value": "Black", "frequency": 9732 }, ... ] }`, most frequent first.

#### `POST /admin/catalog/audits/{id}/apply`
Request: `{ "changes": { "BASE_COLOUR": "Black" } }`. Each value must already exist for that attribute (`400` otherwise). Changing the article type also updates the categories and the garment role. Any open audit can be applied, whatever its verdict, and any attribute can be changed, suggested or not. Response `200`: the audit, `APPLIED`, with `appliedChanges` listing each field's value before and after and its `source`: `SUGGESTED` when the value is the judge's choice for that attribute, `MANUAL` otherwise (`null` for changes applied before 2026-12-07). Example entry: `{ "field": "BASE_COLOUR", "before": "Blue", "after": "Navy Blue", "source": "MANUAL" }`. `409` unless the audit is `OPEN`.

#### `POST /admin/catalog/audits/{id}/revert`
Restores the values from before apply. Response `200`: the audit, `OPEN` again. `409` unless it is `APPLIED`.

#### `POST /admin/catalog/audits/{id}/retire`
Retires the product. Response `200`: the audit, `RETIRED`. `409` unless it is `OPEN`.

#### `POST /admin/catalog/audits/{id}/dismiss`
Response `200`: the audit, `DISMISSED`. `409` unless it is `OPEN`.

#### `POST /admin/catalog/audits/{id}/reopen`
Undoes retire or dismiss; a retired product is restored. Response `200`: the audit, `OPEN` again.

#### `GET /admin/catalog/audits/bulk-preview?minConfidence=0.9`
Response `200`: `{ "minConfidence": 0.9, "audits": 42, "changes": 47 }`: what an `AUDIT_BULK_APPLY` job at that confidence would apply. `minConfidence` outside 0–1 is `400`.

#### `GET /admin/catalog/audits/bulk-retire-preview?maxScore=0.2`
Response `200`: `{ "maxScore": 0.2, "audits": 8 }`: how many open `RETIRE` audits an `AUDIT_BULK_RETIRE` job at that score would retire now. `maxScore` outside 0–1 is `400`.

#### `POST /admin/catalog/products/{id}/restore`
Makes a retired product available again. Response `204`.

### Wear facts

#### `GET /admin/catalog/products/{productId}/wear-profile`
Response `200`:

```json
{
  "productId": "...", "name": "Navy shirt", "articleType": "Shirts", "garmentRole": "TOP", "profiledAt": "2026-12-19T10:00:00",
  "facts": [ { "attribute": "WARMTH", "value": "MEDIUM", "source": "JUDGE", "confidence": 0.87, "options": ["LIGHT", "MEDIUM", "HEAVY"] } ]
}
```
- **`facts`:** one entry per attribute that applies to the role. `LAYER_TYPE` is listed only for tops and outerwear, `GARMENT_LENGTH` only for bottoms and full-body pieces, and `ANY` is a warmth option only for accessories.
- **`source`:** `RULE`, `KEYWORD`, `JUDGE` or `MANUAL`.
- **Errors:** `404` for an unknown product.

#### `PUT /admin/catalog/products/{productId}/wear-profile`
Request: `{ "facts": { "WARMTH": "HEAVY", "LAYER_TYPE": "COAT" } }`, with at least one fact.
- **What changes:** only the facts sent. They are stored as `MANUAL`, and no wear-profile job overwrites them.
- **Response `200`:** the same shape as the `GET`.
- **Errors:** a value outside the options, or a fact that doesn't apply to the role, is `400` with `fieldErrors` keyed `facts.<ATTRIBUTE>`.
- **Logging:** the change is written to the security audit log (`wear_profile_edited`).

### Users

#### `GET /admin/users?query=&page=0&size=20`
Searches accounts by the start of their email (`query` is trimmed and lower-cased; empty lists everyone), ordered by email. `size` is 1–50 (default 20). Response `200`:

```json
{
  "items": [ { "id": "...", "email": "ana@example.com", "displayName": "Ana", "role": "USER", "createdAt": "2026-12-06T10:15:30Z", "completedTryons": 1, "freeTryonUsed": true } ],
  "page": 0, "size": 20, "totalElements": 1, "totalPages": 1
}
```

#### `PUT /admin/users/{userId}/role`
Request: `{ "role": "PREMIUM" }`, `PREMIUM` or `USER`. Response `200`: the updated user. Any other role is `400`; an unknown user `404`; `409` for an `ADMIN` account ("An ADMIN account's role can't be changed here") or your own ("You can't change your own role"). The change applies at the user's next try-on, without signing in again, and is written to the security audit log.

### `POST /admin/catalog/enrich-next`
`ADMIN` only, and only when local Ollama is enabled. Enriches the next product that hasn't been enriched yet.

Response `200`: `{ "enriched": true, "productId": "...", "productDisplayName": "..." }`; `enriched` is `false` when none are left.

### `GET /actuator/health`
Public. Response `200`: `{ "status": "UP" }`. All other `/actuator` endpoints are `ADMIN` only.
