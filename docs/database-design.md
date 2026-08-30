# BookMyShow — Database Design Assignment

Scenario: for a chosen theatre, a user picks one of the next 7 dates and sees the
list of movies playing that day, each with its language/format/audio tag and its
show timings (see the PVR: Nexus screen in the brief).

Runnable SQL lives in [`sql/`](../sql):

| File | Purpose |
|---|---|
| [`01_schema.sql`](../sql/01_schema.sql) | P1 — `CREATE TABLE` statements |
| [`02_sample_data.sql`](../sql/02_sample_data.sql) | P1 — sample rows |
| [`03_shows_by_theatre_and_date.sql`](../sql/03_shows_by_theatre_and_date.sql) | P2 — shows for a given theatre + date |

Run them in that order against MySQL 8.0+:

```bash
mysql -u root -p < sql/01_schema.sql
mysql -u root -p < sql/02_sample_data.sql
mysql -u root -p < sql/03_shows_by_theatre_and_date.sql
```

---

## P1 — Entities, attributes, and table structures

### Entity overview

| Entity | Represents |
|---|---|
| `cities` | City + state a theatre is located in |
| `theatres` | A cinema location (e.g. "PVR: Nexus") |
| `screens` | An individual screen/audi inside a theatre |
| `languages` | Language a show is presented in |
| `formats` | Presentation format (2D, 3D, ...) |
| `audio_types` | Audio tag shown to the user (Dolby Atmos, 4K Dolby 7.1, ...) |
| `genres` | Movie genre |
| `movies` | A film (title, certificate, duration, release date) |
| `movie_genres` | Many-to-many link between movies and genres |
| `shows` | One movie, on one screen, in one language/format/audio, at one date+time |
| `seat_categories` | Seating tier (Normal, Premium, Recliner) |
| `seats` | A physical seat on a screen |
| `show_seat_pricing` | Price of a seat category for a specific show |
| `users` | A registered customer |
| `bookings` | A booking made by a user for a show |
| `booking_seats` | The specific seats held by a booking |

### Attributes per table

**cities**
| Column | Type | Notes |
|---|---|---|
| city_id | INT | PK |
| city_name | VARCHAR(100) | |
| state | VARCHAR(100) | |

**theatres**
| Column | Type | Notes |
|---|---|---|
| theatre_id | INT | PK |
| theatre_name | VARCHAR(150) | |
| address | VARCHAR(255) | |
| city_id | INT | FK → cities |
| pincode | VARCHAR(10) | |

**screens**
| Column | Type | Notes |
|---|---|---|
| screen_id | INT | PK |
| theatre_id | INT | FK → theatres |
| screen_name | VARCHAR(50) | e.g. "Audi 3 (IMAX)" |
| total_seats | INT | |

**languages** / **formats** / **audio_types** / **genres**
| Column | Type | Notes |
|---|---|---|
| `<entity>_id` | INT | PK |
| `<entity>_name` | VARCHAR(50) | UNIQUE |

**movies**
| Column | Type | Notes |
|---|---|---|
| movie_id | INT | PK |
| title | VARCHAR(200) | |
| certificate | VARCHAR(10) | U / UA / A / S |
| duration_minutes | INT | |
| release_date | DATE | |

**movie_genres**
| Column | Type | Notes |
|---|---|---|
| movie_id | INT | PK (composite), FK → movies |
| genre_id | INT | PK (composite), FK → genres |

**shows**
| Column | Type | Notes |
|---|---|---|
| show_id | INT | PK |
| movie_id | INT | FK → movies |
| screen_id | INT | FK → screens |
| language_id | INT | FK → languages |
| format_id | INT | FK → formats |
| audio_type_id | INT | FK → audio_types |
| show_date | DATE | |
| show_time | TIME | |

`(screen_id, show_date, show_time)` is UNIQUE — a screen can't host two shows at once.

**seat_categories**
| Column | Type | Notes |
|---|---|---|
| seat_category_id | INT | PK |
| category_name | VARCHAR(50) | Normal / Premium / Recliner |

**seats**
| Column | Type | Notes |
|---|---|---|
| seat_id | INT | PK |
| screen_id | INT | FK → screens |
| seat_row | VARCHAR(2) | |
| seat_number | INT | |
| seat_category_id | INT | FK → seat_categories |

`(screen_id, seat_row, seat_number)` is UNIQUE.

**show_seat_pricing**
| Column | Type | Notes |
|---|---|---|
| show_id | INT | PK (composite), FK → shows |
| seat_category_id | INT | PK (composite), FK → seat_categories |
| price | DECIMAL(8,2) | |

**users**
| Column | Type | Notes |
|---|---|---|
| user_id | INT | PK |
| name | VARCHAR(100) | |
| email | VARCHAR(150) | UNIQUE |
| phone | VARCHAR(15) | UNIQUE |

**bookings**
| Column | Type | Notes |
|---|---|---|
| booking_id | INT | PK |
| user_id | INT | FK → users |
| show_id | INT | FK → shows |
| booking_datetime | DATETIME | |
| total_amount | DECIMAL(8,2) | |
| status | VARCHAR(20) | CONFIRMED / CANCELLED |

**booking_seats**
| Column | Type | Notes |
|---|---|---|
| booking_id | INT | PK (composite), FK → bookings |
| seat_id | INT | PK (composite), FK → seats |
| price_paid | DECIMAL(8,2) | snapshot of price at booking time |

Full `CREATE TABLE` statements: [`sql/01_schema.sql`](../sql/01_schema.sql).

### Sample rows

**theatres**
| theatre_id | theatre_name | address | city_id | pincode |
|---|---|---|---|---|
| 1 | PVR: Nexus | Nexus Mall, Banjara Hills | 1 | 500034 |

**movies**
| movie_id | title | certificate | duration_minutes | release_date |
|---|---|---|---|---|
| 1 | Dasara | UA | 156 | 2023-03-30 |
| 2 | Kisi Ka Bhai Kisi Ki Jaan | UA | 155 | 2023-04-21 |
| 3 | Tu Jhoothi Main Makkaar | UA | 164 | 2023-03-08 |
| 4 | Avatar: The Way of Water | UA | 192 | 2022-12-16 |

**shows** (theatre 1, 2026-04-25)
| show_id | movie_id | screen_id | language_id | format_id | audio_type_id | show_time |
|---|---|---|---|---|---|---|
| 1 | 1 (Dasara) | 1 | 1 (Telugu) | 1 (2D) | 1 (Standard) | 12:15:00 |
| 2 | 2 (Kisi Ka Bhai...) | 2 | 2 (Hindi) | 1 (2D) | 1 (Standard) | 13:00:00 |
| 3 | 2 (Kisi Ka Bhai...) | 2 | 2 (Hindi) | 1 (2D) | 2 (4K ATMOS) | 16:10:00 |
| 4 | 2 (Kisi Ka Bhai...) | 3 | 2 (Hindi) | 1 (2D) | 4 (4K Dolby 7.1) | 20:20:00 |
| 5 | 3 (Tu Jhoothi...) | 1 | 2 (Hindi) | 1 (2D) | 5 (Dolby 7.1) | 19:20:00 |
| 6 | 3 (Tu Jhoothi...) | 1 | 2 (Hindi) | 1 (2D) | 5 (Dolby 7.1) | 22:30:00 |
| 7 | 4 (Avatar...) | 3 | 3 (English) | 2 (3D) | 6 (Rajmouli 4K) | 13:20:00 |

Full sample-data inserts (all 16 tables): [`sql/02_sample_data.sql`](../sql/02_sample_data.sql).

### Normalization

**1NF — every table satisfies this:**
- Every column holds a single atomic value (no comma-separated lists).
- The movie↔genre relationship, which is many-to-many, is *not* stored as a
  repeating "genres" column on `movies` — it's broken out into the
  `movie_genres` junction table.
- Every table has a primary key that uniquely identifies each row.

**2NF — satisfied by every table with a composite primary key:**
`movie_genres`, `show_seat_pricing`, and `booking_seats` are the tables with
composite PKs. In each, the non-key attribute is fully dependent on the *whole*
key, not part of it:
- `show_seat_pricing.price` depends on both `show_id` *and* `seat_category_id`
  together (a Recliner at a prime-time show can be priced differently from a
  Recliner at a matinee) — not on either column alone.
- `booking_seats.price_paid` depends on the specific (`booking_id`, `seat_id`)
  pair.

**3NF — no transitive dependencies:**
- `theatres` stores `city_id` (a FK) rather than `city_name`/`state` directly.
  If it stored `state` inline, `state` would depend on `city_id`, which
  depends on `theatre_id` — a transitive dependency. The `cities` table
  removes it.
- `shows` stores `movie_id`, `language_id`, `format_id`, `audio_type_id` as
  FKs rather than embedding `title`, `language_name`, `format_name`,
  `audio_type_name` directly, which would make those names transitively
  dependent on `show_id` through the lookup entity.

**BCNF — every determinant is a candidate key:**
- Single-PK tables (`movies`, `theatres`, `screens`, `shows`, `users`,
  `bookings`, `seats`, ...) have no other non-trivial functional dependency
  competing with their PK.
- Composite-PK junction tables (`movie_genres`, `show_seat_pricing`,
  `booking_seats`) have the full composite key as their only candidate key,
  and it determines every other attribute in the row — so there's no
  determinant smaller than a candidate key.

---

## P2 — Shows on a given date at a given theatre

```sql
SET @theatre_name = 'PVR: Nexus';
SET @show_date     = '2026-04-25';

SELECT
    m.title                AS movie_title,
    m.certificate,
    l.language_name        AS language,
    f.format_name           AS `format`,
    a.audio_type_name       AS audio,
    sc.screen_name           AS screen,
    s.show_date,
    s.show_time
FROM shows s
JOIN screens     sc ON sc.screen_id = s.screen_id
JOIN theatres    t  ON t.theatre_id = sc.theatre_id
JOIN movies      m  ON m.movie_id = s.movie_id
JOIN languages   l  ON l.language_id = s.language_id
JOIN formats     f  ON f.format_id = s.format_id
JOIN audio_types a  ON a.audio_type_id = s.audio_type_id
WHERE t.theatre_name = @theatre_name
  AND s.show_date = @show_date
ORDER BY m.title, s.show_time;
```

Against the sample data this returns, grouped implicitly by movie title and
ordered by time — matching the layout in the brief:

| movie_title | certificate | language | format | audio | screen | show_time |
|---|---|---|---|---|---|---|
| Avatar: The Way of Water | UA | English | 3D | Rajmouli 4K | Audi 3 (IMAX) | 13:20:00 |
| Dasara | UA | Telugu | 2D | Standard | Audi 1 | 12:15:00 |
| Kisi Ka Bhai Kisi Ki Jaan | UA | Hindi | 2D | Standard | Audi 2 | 13:00:00 |
| Kisi Ka Bhai Kisi Ki Jaan | UA | Hindi | 2D | 4K ATMOS | Audi 2 | 16:10:00 |
| Kisi Ka Bhai Kisi Ki Jaan | UA | Hindi | 2D | 4K Dolby 7.1 | Audi 3 (IMAX) | 20:20:00 |
| Tu Jhoothi Main Makkaar | UA | Hindi | 2D | Dolby 7.1 | Audi 1 | 19:20:00 |
| Tu Jhoothi Main Makkaar | UA | Hindi | 2D | Dolby 7.1 | Audi 1 | 22:30:00 |

Query file: [`sql/03_shows_by_theatre_and_date.sql`](../sql/03_shows_by_theatre_and_date.sql).
