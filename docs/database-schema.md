# Database schema

PostgreSQL 18 with the [`pgvector`](https://github.com/pgvector/pgvector) extension. The schema is created and changed only by Flyway migrations in [`src/main/resources/db/migration`](../src/main/resources/db/migration); Hibernate runs with `ddl-auto=validate` and never alters it.

## Conventions

- Every table has a `uuid` primary key called `id`, except `user_profiles`, which shares its key with `users`.
- Enumerated values are stored as `text`; the allowed values are listed under [Enumerated values](#enumerated-values).
- Most tables have `created_at` and a nullable `updated_at`. Child rows created together with their parent (`outfit_items`, `ai_prompt_query_outfits`, `tryon_request_items`, `stylist_searches`, `order_items`) and lookup tables have no timestamps.
- Timestamps are `timestamp without time zone`, always written in UTC from the application clock, whatever time zone the server runs in.
- Money is `numeric(10,2)` in EUR. Scores are `numeric(6,4)` between 0 and 1.

## Entity-relationship diagram

```mermaid
erDiagram
    users ||--|| user_profiles : "has"
    users ||--o{ refresh_tokens : "has"
    users ||--o{ user_body_photos : "uploads"
    users ||--o{ user_style_preferences : "prefers"
    style_tags ||--o{ user_style_preferences : ""
    style_tags ||--o{ product_style_tags : ""
    products ||--o{ product_style_tags : "tagged"
    products ||--o{ product_variants : "sold as"
    outfits ||--|{ outfit_items : "contains"
    products ||--o{ outfit_items : ""
    users ||--o{ feed_entries : "sees"
    outfits ||--o{ feed_entries : ""
    outfits ||--o| outfit_popularity : "like counts"
    users ||--o{ user_outfit_interactions : "likes / saves"
    outfits ||--o{ user_outfit_interactions : ""
    users ||--o{ ai_prompt_queries : "runs"
    ai_prompt_queries ||--o{ ai_prompt_query_outfits : "returned"
    outfits ||--o{ ai_prompt_query_outfits : ""
    users ||--o{ tryon_requests : "submits"
    outfits ||--o{ tryon_requests : ""
    tryon_requests ||--|{ tryon_request_items : "renders"
    products ||--o{ tryon_request_items : ""
    users ||--o{ stylist_conversations : "chats"
    stylist_conversations ||--|{ stylist_messages : "contains"
    stylist_conversations ||--o{ stylist_searches : "runs"
    stylist_messages ||--o{ stylist_searches : "confirmed by"
    ai_prompt_queries |o--o| stylist_searches : "results"
    users ||--o{ orders : "places"
    orders ||--|{ order_items : "contains"
    product_variants ||--o{ order_items : ""
    outfits |o--o{ order_items : ""
    users |o--o{ admin_jobs : "starts"
    admin_jobs |o--o{ catalog_audits : "writes"
    products ||--o{ catalog_audits : "audited in"

    users {
        uuid id PK
        text email UK
        text password_hash
        text role
        timestamp created_at
        timestamp updated_at
    }
    user_profiles {
        uuid user_id PK,FK
        text display_name
        date birth_date
        text sex
        numeric height_cm
        numeric weight_kg
        numeric foot_length_cm
        numeric average_budget_per_outfit
        text currency
        text avatar_storage_key
        timestamp avatar_updated_at
        timestamp updated_at
    }
    refresh_tokens {
        uuid id PK
        uuid user_id FK
        text token_hash UK
        timestamp expires_at
        timestamp revoked_at
        timestamp created_at
        timestamp updated_at
    }
    user_body_photos {
        uuid id PK
        uuid user_id FK
        text photo_type
        text storage_key
        timestamp created_at
        timestamp updated_at
    }
    style_tags {
        uuid id PK
        text name UK
    }
    user_style_preferences {
        uuid id PK
        uuid user_id FK
        uuid style_tag_id FK
    }
    products {
        uuid id PK
        text external_id
        text gender
        text master_category
        text sub_category
        text article_type
        text garment_role
        text base_colour
        text season
        int year
        text usage
        text product_display_name
        text fit
        text silhouette
        text pattern
        text material_guess
        text formality
        text occasion
        text primary_color
        text secondary_color
        text layering_role
        text description
        vector text_embedding "2000 dimensions"
        vector text_embedding_next "2000 dimensions"
        text image_url
        numeric base_price
        text currency
        timestamp retired_at
        uuid retired_by FK
        timestamp audited_at
        timestamp created_at
        timestamp updated_at
    }
    product_style_tags {
        uuid id PK
        uuid product_id FK
        uuid style_tag_id FK
    }
    product_variants {
        uuid id PK
        uuid product_id FK
        text size
        int stock_quantity
        int version
    }
    outfits {
        uuid id PK
        text source
        text item_set_hash UK
        numeric compatibility_score
        numeric color_score
        numeric layering_score
        numeric structured_score
        numeric embedding_score
        timestamp created_at
        timestamp updated_at
    }
    outfit_items {
        uuid id PK
        uuid outfit_id FK
        uuid product_id FK
        text slot
    }
    feed_entries {
        uuid id PK
        uuid user_id FK
        uuid outfit_id FK
        numeric rank_score
        bigint position
        text source
        timestamp shown_at
        timestamp created_at
        timestamp updated_at
    }
    user_outfit_interactions {
        uuid id PK
        uuid user_id FK
        uuid outfit_id FK
        text interaction_type
        timestamp created_at
        timestamp updated_at
    }
    outfit_popularity {
        uuid outfit_id PK,FK
        int likes_total
        int likes_recent
        timestamp refreshed_at
    }
    ai_prompt_queries {
        uuid id PK
        uuid user_id FK
        text raw_prompt
        jsonb structured_query
        boolean match_profile
        text status
        text search_basis
        text error_message
        text model
        timestamp created_at
        timestamp updated_at
    }
    ai_prompt_query_outfits {
        uuid id PK
        uuid ai_prompt_query_id FK
        uuid outfit_id FK
        int rank
    }
    tryon_requests {
        uuid id PK
        uuid user_id FK
        uuid outfit_id FK
        text status
        text result_image_storage_key
        text error_message
        timestamp created_at
        timestamp updated_at
        timestamp completed_at
    }
    tryon_request_items {
        uuid id PK
        uuid tryon_request_id FK
        uuid product_id FK
        int sequence_order
        text status
    }
    stylist_conversations {
        uuid id PK
        uuid user_id FK
        text title
        text status
        timestamp created_at
        timestamp updated_at
        timestamp completed_at
    }
    stylist_messages {
        uuid id PK
        uuid conversation_id FK
        int sequence
        text role
        text content
        jsonb proposal
        timestamp created_at
        timestamp updated_at
    }
    stylist_searches {
        uuid id PK
        uuid conversation_id FK
        uuid proposal_message_id FK
        int position
        text title
        text prompt
        boolean match_profile
        text status
        uuid ai_prompt_query_id FK,UK
    }
    orders {
        uuid id PK
        uuid user_id FK
        text status
        numeric total_amount
        text currency
        timestamp created_at
        timestamp updated_at
    }
    order_items {
        uuid id PK
        uuid order_id FK
        uuid product_variant_id FK
        uuid outfit_id FK
        int quantity
        numeric unit_price_at_purchase
    }
    admin_jobs {
        uuid id PK
        text type
        text conflict_group
        text status
        jsonb parameters
        bigint total
        bigint processed
        bigint failed
        int attempt
        uuid started_by FK
        boolean cancel_requested
        text checkpoint
        jsonb recent_errors
        jsonb summary
        timestamp created_at
        timestamp finished_at
    }
    ai_model_settings {
        text role PK
        text model
        boolean previous_active
        uuid updated_by FK
        timestamp updated_at
    }
    catalog_audits {
        uuid id PK
        uuid job_id FK
        uuid product_id FK
        text classifier_model
        jsonb scores
        jsonb suggestions
        numeric score
        text verdict
        text review_status
        jsonb applied_changes
        uuid reviewed_by FK
        timestamp created_at
    }
```

## Tables

Columns are `NOT NULL` unless marked *nullable*.

### Identity

**`users`**: login identity.

| Column | Type | Notes |
|---|---|---|
| `id` | uuid | Primary key |
| `email` | text | Unique; stored lowercase |
| `password_hash` | text | BCrypt hash |
| `role` | text | `USER`, `PREMIUM` or `ADMIN`. Premium and admin accounts can start try-ons; the role is read from this row at each try-on submit, so a change applies at once |
| `free_tryon_request_id` | uuid | *nullable*; references `tryon_requests`, set to null if that request is deleted; unique when set. Null while the account still has its one free try-on; set to the request that claimed it, and cleared again if that render fails |
| `created_at`, `updated_at` | timestamp | `updated_at` nullable |

**`user_profiles`**: one row per user, created at registration.

| Column | Type | Notes |
|---|---|---|
| `user_id` | uuid | Primary key; references `users`, deleted with the user |
| `display_name` | text | *nullable*; 1–40 characters after trimming |
| `birth_date` | date | *nullable* |
| `sex` | text | *nullable*; `MALE`, `FEMALE` or `OTHER`; can be set once |
| `height_cm` | numeric(5,2) | *nullable* |
| `weight_kg` | numeric(5,2) | *nullable* |
| `foot_length_cm` | numeric(4,1) | *nullable* |
| `average_budget_per_outfit` | numeric(10,2) | *nullable*; empty means no budget limit |
| `currency` | text | *nullable*; ISO 4217 code |
| `avatar_storage_key` | text | *nullable*; the profile picture's object key in Cloudflare R2 (`avatars/{userId}.jpg`), set on confirm |
| `avatar_updated_at` | timestamp | *nullable*; changes on every new picture, so clients can refresh their cached copy |
| `match_current_season` | boolean | Default `true`; the feed's starting pieces follow the month's warmth |
| `updated_at` | timestamp | *nullable* |

**`refresh_tokens`**: one row per issued refresh token.

| Column | Type | Notes |
|---|---|---|
| `id` | uuid | Primary key |
| `user_id` | uuid | References `users`, deleted with the user; indexed |
| `token_hash` | text | Unique; SHA-256 of the token, the token itself is never stored |
| `expires_at` | timestamp | |
| `revoked_at` | timestamp | *nullable*; set on rotation, logout or reuse detection |
| `created_at`, `updated_at` | timestamp | `updated_at` nullable |

**`user_body_photos`**: the front and back photos used for try-on.

| Column | Type | Notes |
|---|---|---|
| `id` | uuid | Primary key |
| `user_id` | uuid | References `users`, deleted with the user |
| `photo_type` | text | `FRONT` or `BACK`; unique per user |
| `storage_key` | text | Object key in Cloudflare R2 |
| `created_at`, `updated_at` | timestamp | `updated_at` changes on every re-upload |

**`style_tags`**: the fixed vocabulary of 12 styles (minimalist, streetwear, preppy, athleisure, vintage, bohemian, formal, casual, edgy, romantic, classic, sporty).

| Column | Type | Notes |
|---|---|---|
| `id` | uuid | Primary key |
| `name` | text | Unique |

**`user_style_preferences`**: `user_id` → `users` (deleted with the user), `style_tag_id` → `style_tags`; the pair is unique.

### Catalog

**`products`**: about 44,000 products from the [Fashion Product Images dataset](https://www.kaggle.com/datasets/paramaggarwal/fashion-product-images-dataset), enriched by a vision model.

| Column | Type | Notes |
|---|---|---|
| `id` | uuid | Primary key |
| `external_id` | text | Dataset id |
| `gender` | text | *nullable*; `Men`, `Women`, `Boys`, `Girls` or `Unisex` |
| `master_category`, `sub_category`, `article_type` | text | *nullable*; from the dataset |
| `garment_role` | text | *nullable*; `TOP`, `BOTTOM`, `FULL_BODY`, `FOOTWEAR`, `OUTERWEAR` or `ACCESSORY`, derived from `article_type` (watches are accessories since V29). Without a role a product never appears in outfits and isn't audited |
| `base_colour`, `season`, `usage`, `product_display_name`, `image_url` | text | *nullable*; from the dataset. `image_url` is stored as the dataset has it (`http://`) and upgraded to `https://` when read |
| `year` | integer | *nullable* |
| `fit`, `silhouette`, `pattern`, `material_guess`, `formality`, `occasion`, `primary_color`, `secondary_color`, `layering_role`, `description` | text | *nullable*; from enrichment |
| `text_embedding` | vector(2000) | *nullable*; embedding of `description` by the active embedding model |
| `text_embedding_next` | vector(2000) | *nullable*; the shadow embedding, filled for a new model before it is activated (or holding the previous model after an activation, for rollback). Activating swaps the two columns and their indexes by renaming them |
| `base_price` | numeric(10,2) | *nullable*; generated at enrichment |
| `currency` | text | *nullable*; always EUR |
| `retired_at` | timestamp | *nullable*; set when an admin retires the product. A retired product never appears in new outfits, alternatives or search results; existing outfits still show it, marked unavailable |
| `retired_by` | uuid | *nullable*; references `users`, set to null if that user is deleted |
| `audited_at` | timestamp | *nullable*; set when a catalog audit of the product is saved, moved forward by a re-audit, never cleared by a review action. The audit job skips products that have it unless re-auditing |
| `warmth` | text | *nullable*; `LIGHT`, `MEDIUM`, `HEAVY`, or `ANY` for accessories worn in any weather |
| `formality_level` | text | *nullable*; `ACTIVE`, `CASUAL`, `SMART` or `FORMAL` |
| `tradition` | text | *nullable*; `WESTERN`, `ETHNIC` or `UNIVERSAL` |
| `pattern_level` | text | *nullable*; `PLAIN`, `SUBTLE` or `BOLD` |
| `layer_type` | text | *nullable*; tops `UNDERLAYER`, `COLLARED` or `BULKY`; outerwear `OPEN`, `VEST`, `HOODED` or `COAT`; null for other roles |
| `garment_length` | text | *nullable*; `SHORT`, `KNEE` or `LONG` for bottoms and full-body pieces; null for other roles |
| `wear_profiled_at` | timestamp | *nullable*; set when the wear-profile job saves the six values above. Cleared when the article type, usage or role changes, so the next run redoes the product |
| `wear_profile_meta` | jsonb | *nullable*; per wear attribute, where the value came from (`RULE`, `KEYWORD`, `JUDGE` or `MANUAL`) and, for the judge, its confidence. No job overwrites a `MANUAL` value |
| `open_retire` | boolean | `true` while the product's latest audit is an open `RETIRE` finding; kept in step by the audit code, so outfit queries never read `catalog_audits`. A product is **outfit-eligible** when it is described, has a role, a colour and an embedding, is audited, isn't retired and `open_retire` is false; generated outfits use only eligible products that are also profiled |
| `created_at`, `updated_at` | timestamp | `updated_at` nullable |

**`product_style_tags`**: `product_id` → `products` (deleted with the product), `style_tag_id` → `style_tags`; the pair is unique.

**`product_variants`**: purchasable sizes, with synthetic stock for now.

| Column | Type | Notes |
|---|---|---|
| `id` | uuid | Primary key |
| `product_id` | uuid | References `products`, deleted with the product |
| `size` | text | S, M, L or XL |
| `stock_quantity` | integer | |
| `version` | integer | Optimistic-locking counter, default 0 |

### Outfits and feed

**`outfits`**: a combination of products. Outfits are shared between users and never modified; every edit creates a new outfit, or reuses an existing one with the same products.

| Column | Type | Notes |
|---|---|---|
| `id` | uuid | Primary key |
| `source` | text | `PROFILE_GENERATED`, `AI_PROMPT`, `MANUAL_SWAP`, `MANUAL_REMOVAL` or `MANUAL_ADDITION` |
| `item_set_hash` | text | Unique hash of the sorted product ids |
| `compatibility_score` | numeric(6,4) | *nullable*; the overall score |
| `color_score`, `layering_score`, `structured_score`, `embedding_score` | numeric(6,4) | Score components |
| `formality_score`, `pattern_score` | numeric(6,4) | *nullable*; score components since score version 2 |
| `score_version` | smallint | `1` for outfits scored before 15.17, `2` for the current score (similarity 0.45, colour 0.20, formality 0.15, pattern 0.10, layering 0.10); the re-score job moves old outfits to 2 |
| `created_at`, `updated_at` | timestamp | `updated_at` nullable |

**`outfit_items`**

| Column | Type | Notes |
|---|---|---|
| `id` | uuid | Primary key |
| `outfit_id` | uuid | References `outfits`, deleted with the outfit; indexed |
| `product_id` | uuid | References `products` |
| `slot` | text | The product's garment role when the outfit was created |

**`feed_entries`**: one user's personalized feed, served as a queue in `position` order.

| Column | Type | Notes |
|---|---|---|
| `id` | uuid | Primary key |
| `user_id` | uuid | References `users`, deleted with the user |
| `outfit_id` | uuid | References `outfits`; unique per user, so an outfit is never shown twice |
| `rank_score` | numeric(6,4) | Personalized score |
| `position` | bigint | From the sequence `feed_entry_position_seq`; a refill's entries are added after everything already queued, its three sources interleaved and each in rank order. The feed is served in this order |
| `source` | text | `FOR_YOU`, `NEW_STYLES` or `LIKED_BY_OTHERS` (`CHECK`); where the entry came from. Entries from before V32 are `FOR_YOU` |
| `shown_at` | timestamp | *nullable*; set once the entry has been served |
| `created_at`, `updated_at` | timestamp | `updated_at` nullable |

**`user_outfit_interactions`**: likes and saves.

| Column | Type | Notes |
|---|---|---|
| `id` | uuid | Primary key |
| `user_id` | uuid | References `users`, deleted with the user |
| `outfit_id` | uuid | References `outfits` |
| `interaction_type` | text | `LIKE`, `SAVE` or `SHARE`; unique per user and outfit |
| `created_at`, `updated_at` | timestamp | `updated_at` nullable |

**`outfit_popularity`**: like counts per outfit, rewritten every 10 minutes (and at startup) by one aggregate statement, so the feed never counts likes on the fly.

| Column | Type | Notes |
|---|---|---|
| `outfit_id` | uuid | Primary key; references `outfits`, deleted with it |
| `likes_total` | int | All current likes |
| `likes_recent` | int | Likes from the last 30 days |
| `refreshed_at` | timestamp | The count that wrote the row. Outfits with no likes left are removed |

### AI prompt log

**`ai_prompt_queries`**: one row per prompt search, successful or not.

| Column | Type | Notes |
|---|---|---|
| `id` | uuid | Primary key |
| `user_id` | uuid | References `users`, deleted with the user |
| `raw_prompt` | text | |
| `structured_query` | jsonb | *nullable*; what the model extracted |
| `match_profile` | boolean | Whether the user's profile supplied gender and budget |
| `status` | text | `SUCCESS` or `FAILED` |
| `search_basis` | text | How the results were found: `TAILORED` (the prompt as asked), `GENERIC` (general outfits, from the AI or the generic request), `RAW_TEXT` (the prompt's own words), `GENERIC_PHRASE` (the built-in phrase, for a flagged prompt). Failed rows record `TAILORED`; rows from before V22 read as `TAILORED` |
| `error_message` | text | *nullable* |
| `model` | text | The chat model that handled the prompt |
| `created_at`, `updated_at` | timestamp | `updated_at` nullable |

**`ai_prompt_query_outfits`**: the outfits a successful prompt returned. `ai_prompt_query_id` → `ai_prompt_queries` (deleted with it), `outfit_id` → `outfits`, `rank` (0 = best). The query and outfit pair is unique.

### Virtual try-on

**`tryon_requests`**

| Column | Type | Notes |
|---|---|---|
| `id` | uuid | Primary key |
| `user_id` | uuid | References `users`, deleted with the user |
| `outfit_id` | uuid | *nullable*; references `outfits` |
| `status` | text | `PENDING`, `PROCESSING`, `COMPLETE` or `FAILED` |
| `result_image_storage_key` | text | *nullable*; object key in Cloudflare R2 |
| `error_message` | text | *nullable* |
| `created_at`, `updated_at` | timestamp | `updated_at` nullable |
| `completed_at` | timestamp | *nullable*; set on `COMPLETE` and `FAILED` |

**`tryon_request_items`**: the garments rendered one after another. `tryon_request_id` → `tryon_requests` (deleted with it), `product_id` → `products`, `sequence_order`, and `status` (`PENDING`, `COMPLETE` or `FAILED`).

### Stylist chat

**`stylist_conversations`**

| Column | Type | Notes |
|---|---|---|
| `id` | uuid | Primary key |
| `user_id` | uuid | References `users`, deleted with the user |
| `title` | text | *nullable*; taken from the latest summary |
| `status` | text | `OPEN`, `EXECUTING`, `COMPLETE` or `FAILED` |
| `created_at`, `updated_at` | timestamp | `updated_at` changes on every message |
| `completed_at` | timestamp | *nullable* |

**`stylist_messages`**

| Column | Type | Notes |
|---|---|---|
| `id` | uuid | Primary key |
| `conversation_id` | uuid | References `stylist_conversations`, deleted with it |
| `sequence` | integer | 0-based position; unique per conversation |
| `role` | text | `USER` or `ASSISTANT` |
| `content` | text | |
| `proposal` | jsonb | *nullable*; on an assistant summary: `{title, summary, prompt, matchProfile}` |
| `created_at`, `updated_at` | timestamp | `updated_at` nullable |

**`stylist_searches`**: the search a confirmed summary runs.

| Column | Type | Notes |
|---|---|---|
| `id` | uuid | Primary key |
| `conversation_id` | uuid | References `stylist_conversations`, deleted with it |
| `proposal_message_id` | uuid | References the confirmed `stylist_messages` row; indexed |
| `position` | integer | Unique per conversation |
| `title`, `prompt` | text | |
| `match_profile` | boolean | |
| `status` | text | `PENDING`, `SUCCEEDED` or `FAILED` |
| `ai_prompt_query_id` | uuid | *nullable*, unique; references `ai_prompt_queries`, set to null if that row is deleted |

### Admin

**`admin_jobs`**: long-running operator jobs (embedding, the catalog audit, bulk apply, cache and feed upkeep), run in the background and followed from the admin console.

| Column | Type | Notes |
|---|---|---|
| `id` | uuid | Primary key |
| `type` | text | `EMBED_MISSING`, `REEMBED_ALL`, `CATALOG_AUDIT`, `AUDIT_BULK_APPLY`, `AUDIT_BULK_RETIRE`, `AUDIT_PIN_REPAIR`, `WEAR_PROFILE`, `CLEAR_OUTFIT_CACHE` or `DROP_RETIRED_FEED_ENTRIES` |
| `conflict_group` | text | Jobs in the same group never run at the same time (both embedding jobs share `EMBEDDINGS`) |
| `status` | text | See [Enumerated values](#enumerated-values). At most one `QUEUED`, `RUNNING` or `CANCELLING` job per type and per conflict group |
| `parameters` | jsonb | What the job was started with: `limit`, `model`, `thresholds`, `minConfidence`, `reaudit` |
| `total`, `processed`, `failed` | bigint | Progress; `processed` carries on across resumes |
| `processed_at_attempt_start` | bigint | Progress when the current attempt began, for the rate and ETA |
| `attempt` | integer | 1, plus one per resume |
| `started_by` | uuid | *nullable*; references `users`, set to null if that user is deleted |
| `cancel_requested` | boolean | Checked by the job between chunks |
| `checkpoint` | text | *nullable*; where a resumed job continues |
| `recent_errors` | jsonb | The last 20 item errors |
| `summary` | jsonb | Per-type counters, for example verdict counts and the judge's tokens for an audit |
| `error_message` | text | *nullable*; why the whole job failed |
| `created_at`, `updated_at` | timestamp | `updated_at` nullable |
| `started_at`, `last_progress_at`, `finished_at` | timestamp | *nullable*. A running job that makes no progress for 5 minutes is marked `INTERRUPTED`; so is every running job when the app restarts |

**`ai_model_settings`**: the AI model chosen per role at runtime, within the allow-lists in the configuration. A role with no row uses the configured default.

| Column | Type | Notes |
|---|---|---|
| `role` | text | Primary key; `CHAT`, `CLASSIFIER`, `EMBEDDING` or `EMBEDDING_SHADOW` |
| `model` | text | The model id, for example `openai/gpt-oss-120b`, `nace-ai/drex-max-v2`, `Qwen/Qwen3-Embedding-4B` |
| `previous_active` | boolean | On `EMBEDDING_SHADOW`: the shadow holds the previously active model's complete vectors, so a rollback is possible |
| `updated_by` | uuid | *nullable*; references `users`, set to null if that user is deleted |
| `updated_at` | timestamp | |

**`catalog_audits`**: one row per product audited by the judge (a decision model on DeepInfra).

| Column | Type | Notes |
|---|---|---|
| `id` | uuid | Primary key |
| `job_id` | uuid | *nullable*; references `admin_jobs`, set to null if the job is deleted |
| `product_id` | uuid | References `products`, deleted with the product |
| `classifier_model` | text | The judge model that answered |
| `thresholds` | jsonb | The per-check thresholds the verdict used |
| `scores` | jsonb | Pass 1: the probability, per check, that the current value is right (`single_item`, `name`, `gender`, `article_type`, `base_colour`, `usage`) |
| `suggestions` | jsonb | Pass 2, for low checks only: the judge's choice from the column's values, its confidence, the current value's probability and the top 5 |
| `score` | numeric(6,4) | The lowest pass-1 probability; the review queue sorts by it |
| `verdict` | text | `RETIRE`, `FIX`, `REVIEW` or `OK` |
| `review_status` | text | `OPEN`, `APPLIED`, `RETIRED`, `DISMISSED` or `SUPERSEDED`. `OK` rows are stored `DISMISSED` with no reviewer; a new audit of the product supersedes its older open row |
| `applied_changes` | jsonb | *nullable*; the fields changed by apply, with their values before (so the change can be reverted) and their source, `SUGGESTED` or `MANUAL` (absent before V29's release) |
| `reviewed_by` | uuid | *nullable*; references `users`, set to null if that user is deleted |
| `reviewed_at` | timestamp | *nullable* |
| `created_at`, `updated_at` | timestamp | `updated_at` nullable |

### Commerce (not used yet)

**`orders`**: `user_id` → `users` (not deleted with the user, so deleting an account that has orders would fail), `status` (`pending`, `paid`, `fulfilled` or `cancelled`), `total_amount` numeric(10,2), `currency`, timestamps.

**`order_items`**: `order_id` → `orders` (deleted with it), `product_variant_id` → `product_variants`, *nullable* `outfit_id` → `outfits`, `quantity`, `unit_price_at_purchase` numeric(10,2).

## Indexes

Besides primary keys and the unique constraints above:

| Index | Definition | Purpose |
|---|---|---|
| `idx_products_text_embedding_hnsw` | HNSW on `(text_embedding::halfvec(2000)) halfvec_cosine_ops`, `m = 16`, `ef_construction = 64` | Nearest-neighbour product search |
| `idx_feed_entries_user_position_unseen` | `feed_entries (user_id, position) WHERE shown_at IS NULL` | Feed pagination |
| `idx_feed_entries_user_position` | `feed_entries (user_id, position)` | The outfit engine's recent window and per-product exposure |
| `idx_feed_entries_unseen_outfit` | `feed_entries (outfit_id) WHERE shown_at IS NULL` | Cleaning the feed |
| `idx_outfits_score_version_pending` | `outfits (id) WHERE score_version < 2` | The re-score job |
| `idx_outfit_popularity_recent` | `outfit_popularity (likes_recent DESC, likes_total DESC)` | Picking "Liked by others" outfits |
| `uq_users_free_tryon_request_id` | Unique `users (free_tryon_request_id) WHERE free_tryon_request_id IS NOT NULL` | One free try-on per request |
| `idx_users_email_prefix` | `users (email text_pattern_ops)` | Admin user search by email prefix |
| `idx_products_wear_profile_pending` | `products (id) WHERE wear_profiled_at IS NULL AND retired_at IS NULL AND description IS NOT NULL AND garment_role IS NOT NULL` | The wear-profile job's default scope |
| `idx_outfit_items_outfit_id` | `outfit_items (outfit_id)` | Loading outfits |
| `idx_product_style_tags_style_tag_id` | `product_style_tags (style_tag_id)` | Products by style tag |
| `idx_user_outfit_interactions_outfit_id_interaction_type` | `user_outfit_interactions (outfit_id, interaction_type)` | Like counts |
| `idx_refresh_tokens_user_id` | `refresh_tokens (user_id)` | Revoking a user's tokens |
| `idx_tryon_requests_user_id_outfit_id` | `tryon_requests (user_id, outfit_id)` | Reusing renders |
| `idx_tryon_request_items_tryon_request_id` | `tryon_request_items (tryon_request_id)` | Loading a render's steps |
| `idx_stylist_conversations_user_id_updated_at_id` | `stylist_conversations (user_id, updated_at DESC, id DESC)` | Chat list |
| `idx_stylist_conversations_executing_updated_at` | `stylist_conversations (updated_at) WHERE status = 'EXECUTING'` | Recovering stuck searches |
| `idx_stylist_searches_proposal_message_id` | `stylist_searches (proposal_message_id)` | Deleting chats |
| `idx_products_text_embedding_next_hnsw` | Same as the live index, on `text_embedding_next`; built by the re-embed job, not by a migration | Ready for activation |
| `uq_admin_jobs_active_type` | Unique `admin_jobs (type) WHERE status IN ('QUEUED', 'RUNNING', 'CANCELLING')` | One active job per type |
| `uq_admin_jobs_active_conflict_group` | Unique `admin_jobs (conflict_group)`, same condition | One active job per conflict group |
| `idx_admin_jobs_created_at_id` | `admin_jobs (created_at DESC, id DESC)` | Job history |
| `idx_catalog_audits_review_status_score` | `catalog_audits (review_status, score, id)` | The review queue |
| `idx_catalog_audits_product_id` | `catalog_audits (product_id)` | A product's audits |
| `idx_catalog_audits_job_id` | `catalog_audits (job_id)` | A job's audits |
| `idx_products_audit_pending` | `products (id) WHERE audited_at IS NULL AND retired_at IS NULL AND description IS NOT NULL AND garment_role IS NOT NULL` | Products still to audit |

Every database connection sets `hnsw.ef_search = 100`, `hnsw.iterative_scan = relaxed_order` and `plan_cache_mode = force_custom_plan`.

## Enumerated values

| Column | Values |
|---|---|
| `users.role` | `USER`, `PREMIUM`, `ADMIN` |
| `user_profiles.sex` | `MALE`, `FEMALE`, `OTHER` |
| `user_body_photos.photo_type` | `FRONT`, `BACK` |
| `products.garment_role`, `outfit_items.slot` | `TOP`, `BOTTOM`, `FULL_BODY`, `FOOTWEAR`, `OUTERWEAR`, `ACCESSORY` |
| `products.gender` | `Men`, `Women`, `Boys`, `Girls`, `Unisex` |
| `products.warmth` | `LIGHT`, `MEDIUM`, `HEAVY`, `ANY` |
| `products.formality_level` | `ACTIVE`, `CASUAL`, `SMART`, `FORMAL` |
| `products.tradition` | `WESTERN`, `ETHNIC`, `UNIVERSAL` |
| `products.pattern_level` | `PLAIN`, `SUBTLE`, `BOLD` |
| `products.layer_type` | `UNDERLAYER`, `COLLARED`, `BULKY` (tops); `OPEN`, `VEST`, `HOODED`, `COAT` (outerwear) |
| `products.garment_length` | `SHORT`, `KNEE`, `LONG` |
| `outfits.source` | `PROFILE_GENERATED`, `AI_PROMPT`, `MANUAL_SWAP`, `MANUAL_REMOVAL`, `MANUAL_ADDITION` |
| `user_outfit_interactions.interaction_type` | `LIKE`, `SAVE`, `SHARE` |
| `ai_prompt_queries.status` | `SUCCESS`, `FAILED` |
| `tryon_requests.status` | `PENDING`, `PROCESSING`, `COMPLETE`, `FAILED` |
| `tryon_request_items.status` | `PENDING`, `COMPLETE`, `FAILED` |
| `stylist_conversations.status` | `OPEN`, `EXECUTING`, `COMPLETE`, `FAILED` |
| `stylist_messages.role` | `USER`, `ASSISTANT` |
| `stylist_searches.status` | `PENDING`, `SUCCEEDED`, `FAILED` |
| `admin_jobs.type` | `EMBED_MISSING`, `REEMBED_ALL`, `CATALOG_AUDIT`, `AUDIT_BULK_APPLY`, `AUDIT_BULK_RETIRE`, `AUDIT_PIN_REPAIR`, `WEAR_PROFILE`, `CLEAR_OUTFIT_CACHE`, `DROP_RETIRED_FEED_ENTRIES` |
| `admin_jobs.status` | `QUEUED`, `RUNNING`, `CANCELLING`, `SUCCEEDED`, `FAILED`, `CANCELLED`, `INTERRUPTED` |
| `ai_model_settings.role` | `CHAT`, `CLASSIFIER`, `EMBEDDING`, `EMBEDDING_SHADOW` |
| `catalog_audits.verdict` | `RETIRE`, `FIX`, `REVIEW`, `OK` |
| `catalog_audits.review_status` | `OPEN`, `APPLIED`, `RETIRED`, `DISMISSED`, `SUPERSEDED` |

## Data kept in Redis

Redis holds only short-lived data that can be rebuilt: rate-limit counters, a lock that prevents two feed refills for the same user at once, and caches of outfit views (12 hours), the style-tag list and the catalog's occasion list (24 hours each). Outfit views (key prefix `sewlect:outfit:view:v5:`) are also evicted when a product in them is retired, restored or corrected, and the admin console can clear them all. Every key expires on its own, and losing Redis data never loses anything permanent.

## Migrations

| Version | Change |
|---|---|
| V0 | Enable `pgvector` |
| V1–V5 | Initial schema: identity and profile, catalog, outfits and feed, try-on, commerce |
| V6 | Rename storage-key columns |
| V7 | User roles and refresh tokens |
| V8 | Seed the 12 style tags |
| V9 | Catalog enrichment columns |
| V10 | Embedding dimension 2000 |
| V11 | Garment roles and outfit item-set hash |
| V12 | Outfit score components, feed uniqueness and pagination index |
| V13 | Status and error message on prompt queries |
| V14 | Prompt query outfits and `match_profile` |
| V15 | Foreign-key indexes |
| V16 | HNSW vector index |
| V17 | Model name on prompt queries |
| V18 | Stylist tables |
| V19 | Stylist search index |
| V20 | Single-search stylist summaries |
| V21 | Display name on user profiles |
| V22 | Search basis on prompt queries |
| V23 | Admin jobs |
| V24 | AI model settings |
| V25 | Product retirement and the shadow embedding column |
| V26 | Catalog audits |
| V27 | Profile picture on user profiles |
| V28 | Audited marker on products (backfilled), its index, and removal of Jev judge settings |
| V29 | Watches become accessories; the pending-audit index requires a garment role |
| V30 | Feed queue positions; Premium's free try-on and the email-prefix index; the wear-profile columns, checks and index; removal of the retired Drex Max selection |
| V31 | The season setting on profiles; score version 2 columns on outfits; `products.open_retire` (backfilled); feed and re-score indexes |
| V32 | `feed_entries.source`; `outfit_popularity` and its index |
