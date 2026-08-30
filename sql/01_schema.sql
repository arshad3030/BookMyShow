-- ============================================================================
-- BookMyShow - Database Schema (P1)
-- Target: MySQL 8.0+
-- Run this file top-to-bottom; tables are created in FK-dependency order.
-- ============================================================================

DROP DATABASE IF EXISTS bookmyshow;
CREATE DATABASE bookmyshow;
USE bookmyshow;

-- ----------------------------------------------------------------------------
-- cities: normalizes city/state out of theatres (avoids transitive dependency
-- theatre_id -> city_id -> state)
-- ----------------------------------------------------------------------------
CREATE TABLE cities (
    city_id     INT AUTO_INCREMENT PRIMARY KEY,
    city_name   VARCHAR(100) NOT NULL,
    state       VARCHAR(100) NOT NULL,
    UNIQUE KEY uq_city (city_name, state)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- theatres
-- ----------------------------------------------------------------------------
CREATE TABLE theatres (
    theatre_id      INT AUTO_INCREMENT PRIMARY KEY,
    theatre_name    VARCHAR(150) NOT NULL,
    address         VARCHAR(255) NOT NULL,
    city_id         INT NOT NULL,
    pincode         VARCHAR(10) NOT NULL,
    CONSTRAINT fk_theatre_city FOREIGN KEY (city_id) REFERENCES cities(city_id)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- screens (a.k.a. "audi") - each belongs to exactly one theatre
-- ----------------------------------------------------------------------------
CREATE TABLE screens (
    screen_id       INT AUTO_INCREMENT PRIMARY KEY,
    theatre_id      INT NOT NULL,
    screen_name     VARCHAR(50) NOT NULL,
    total_seats     INT NOT NULL,
    CONSTRAINT fk_screen_theatre FOREIGN KEY (theatre_id) REFERENCES theatres(theatre_id),
    UNIQUE KEY uq_screen_per_theatre (theatre_id, screen_name)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- lookup tables: language / format / audio type
-- kept as separate tables (instead of free-text columns on `shows`) so a
-- show's language/format/audio is a FK, not a repeated, mis-typeable string.
-- ----------------------------------------------------------------------------
CREATE TABLE languages (
    language_id     INT AUTO_INCREMENT PRIMARY KEY,
    language_name   VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE formats (
    format_id       INT AUTO_INCREMENT PRIMARY KEY,
    format_name     VARCHAR(50) NOT NULL UNIQUE   -- 2D, 3D, IMAX 3D, 4DX ...
) ENGINE=InnoDB;

CREATE TABLE audio_types (
    audio_type_id   INT AUTO_INCREMENT PRIMARY KEY,
    audio_type_name VARCHAR(50) NOT NULL UNIQUE   -- Standard, 4K Dolby Atmos, Dolby 7.1 ...
) ENGINE=InnoDB;

CREATE TABLE genres (
    genre_id        INT AUTO_INCREMENT PRIMARY KEY,
    genre_name      VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- movies
-- ----------------------------------------------------------------------------
CREATE TABLE movies (
    movie_id            INT AUTO_INCREMENT PRIMARY KEY,
    title               VARCHAR(200) NOT NULL,
    certificate         VARCHAR(10) NOT NULL,   -- U, UA, A, S
    duration_minutes    INT NOT NULL,
    release_date        DATE NOT NULL
) ENGINE=InnoDB;

-- movie <-> genre is many-to-many, so it needs its own junction table
-- (a movie_genres.genre_name column on `movies` would violate 1NF as a
-- repeating group / comma-separated list)
CREATE TABLE movie_genres (
    movie_id    INT NOT NULL,
    genre_id    INT NOT NULL,
    PRIMARY KEY (movie_id, genre_id),
    CONSTRAINT fk_mg_movie FOREIGN KEY (movie_id) REFERENCES movies(movie_id),
    CONSTRAINT fk_mg_genre FOREIGN KEY (genre_id) REFERENCES genres(genre_id)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- shows: one row = one movie playing on one screen, in one language/format/
-- audio combo, at one date+time. This is the entity the app screen in the
-- brief is rendering (per-theatre, per-date list of movies + show times).
-- ----------------------------------------------------------------------------
CREATE TABLE shows (
    show_id         INT AUTO_INCREMENT PRIMARY KEY,
    movie_id        INT NOT NULL,
    screen_id       INT NOT NULL,
    language_id     INT NOT NULL,
    format_id       INT NOT NULL,
    audio_type_id   INT NOT NULL,
    show_date       DATE NOT NULL,
    show_time       TIME NOT NULL,
    CONSTRAINT fk_show_movie      FOREIGN KEY (movie_id)      REFERENCES movies(movie_id),
    CONSTRAINT fk_show_screen     FOREIGN KEY (screen_id)     REFERENCES screens(screen_id),
    CONSTRAINT fk_show_language   FOREIGN KEY (language_id)   REFERENCES languages(language_id),
    CONSTRAINT fk_show_format     FOREIGN KEY (format_id)     REFERENCES formats(format_id),
    CONSTRAINT fk_show_audio      FOREIGN KEY (audio_type_id) REFERENCES audio_types(audio_type_id),
    -- a screen can only run one show at a given date+time
    UNIQUE KEY uq_screen_slot (screen_id, show_date, show_time)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- seat categories, seats, per-show pricing
-- ----------------------------------------------------------------------------
CREATE TABLE seat_categories (
    seat_category_id    INT AUTO_INCREMENT PRIMARY KEY,
    category_name       VARCHAR(50) NOT NULL UNIQUE   -- Normal, Premium, Recliner
) ENGINE=InnoDB;

CREATE TABLE seats (
    seat_id             INT AUTO_INCREMENT PRIMARY KEY,
    screen_id           INT NOT NULL,
    seat_row            VARCHAR(2) NOT NULL,
    seat_number         INT NOT NULL,
    seat_category_id    INT NOT NULL,
    CONSTRAINT fk_seat_screen   FOREIGN KEY (screen_id)        REFERENCES screens(screen_id),
    CONSTRAINT fk_seat_category FOREIGN KEY (seat_category_id) REFERENCES seat_categories(seat_category_id),
    UNIQUE KEY uq_seat_per_screen (screen_id, seat_row, seat_number)
) ENGINE=InnoDB;

-- price depends on the (show, seat_category) pair, not on the show or the
-- category alone -- e.g. a Recliner may cost more for a prime-time show
CREATE TABLE show_seat_pricing (
    show_id             INT NOT NULL,
    seat_category_id    INT NOT NULL,
    price                DECIMAL(8,2) NOT NULL,
    PRIMARY KEY (show_id, seat_category_id),
    CONSTRAINT fk_ssp_show     FOREIGN KEY (show_id)          REFERENCES shows(show_id),
    CONSTRAINT fk_ssp_category FOREIGN KEY (seat_category_id) REFERENCES seat_categories(seat_category_id)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- users / bookings
-- ----------------------------------------------------------------------------
CREATE TABLE users (
    user_id     INT AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    email       VARCHAR(150) NOT NULL UNIQUE,
    phone       VARCHAR(15) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE bookings (
    booking_id          INT AUTO_INCREMENT PRIMARY KEY,
    user_id              INT NOT NULL,
    show_id              INT NOT NULL,
    booking_datetime     DATETIME NOT NULL,
    total_amount         DECIMAL(8,2) NOT NULL,
    status               VARCHAR(20) NOT NULL DEFAULT 'CONFIRMED',
    CONSTRAINT fk_booking_user FOREIGN KEY (user_id) REFERENCES users(user_id),
    CONSTRAINT fk_booking_show FOREIGN KEY (show_id) REFERENCES shows(show_id)
) ENGINE=InnoDB;

-- which physical seats were taken by a booking. price_paid is stored (not
-- looked up from show_seat_pricing at read time) because pricing can change
-- after the booking was made -- history must stay accurate.
CREATE TABLE booking_seats (
    booking_id  INT NOT NULL,
    seat_id     INT NOT NULL,
    price_paid  DECIMAL(8,2) NOT NULL,
    PRIMARY KEY (booking_id, seat_id),
    CONSTRAINT fk_bs_booking FOREIGN KEY (booking_id) REFERENCES bookings(booking_id),
    CONSTRAINT fk_bs_seat    FOREIGN KEY (seat_id)    REFERENCES seats(seat_id)
) ENGINE=InnoDB;
