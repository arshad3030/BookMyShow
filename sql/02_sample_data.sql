-- ============================================================================
-- BookMyShow - Sample data (P1)
-- Run 01_schema.sql first. Models the scenario in the brief:
-- theatre "PVR: Nexus", date 2026-04-25, with the movies/showtimes shown.
-- ============================================================================

USE bookmyshow;

INSERT INTO cities (city_name, state) VALUES
    ('Hyderabad', 'Telangana');

INSERT INTO theatres (theatre_name, address, city_id, pincode) VALUES
    ('PVR: Nexus', 'Nexus Mall, Banjara Hills', 1, '500034');

INSERT INTO screens (theatre_id, screen_name, total_seats) VALUES
    (1, 'Audi 1', 180),
    (1, 'Audi 2', 150),
    (1, 'Audi 3 (IMAX)', 220);

INSERT INTO languages (language_name) VALUES
    ('Telugu'), ('Hindi'), ('English');

INSERT INTO formats (format_name) VALUES
    ('2D'), ('3D');

INSERT INTO audio_types (audio_type_name) VALUES
    ('Standard'), ('4K ATMOS'), ('4K Dolby Atmos'), ('4K Dolby 7.1'), ('Dolby 7.1'), ('Rajmouli 4K');

INSERT INTO genres (genre_name) VALUES
    ('Action'), ('Drama'), ('Adventure'), ('Sci-Fi');

INSERT INTO movies (title, certificate, duration_minutes, release_date) VALUES
    ('Dasara', 'UA', 156, '2023-03-30'),
    ('Kisi Ka Bhai Kisi Ki Jaan', 'UA', 155, '2023-04-21'),
    ('Tu Jhoothi Main Makkaar', 'UA', 164, '2023-03-08'),
    ('Avatar: The Way of Water', 'UA', 192, '2022-12-16');

INSERT INTO movie_genres (movie_id, genre_id) VALUES
    (1, 1), (1, 2),   -- Dasara: Action, Drama
    (2, 1), (2, 2),   -- Kisi Ka Bhai Kisi Ki Jaan: Action, Drama
    (3, 2),           -- Tu Jhoothi Main Makkaar: Drama
    (4, 3), (4, 4);   -- Avatar: Adventure, Sci-Fi

-- shows for 2026-04-25 at PVR: Nexus (theatre_id = 1)
INSERT INTO shows (movie_id, screen_id, language_id, format_id, audio_type_id, show_date, show_time) VALUES
    (1, 1, 1, 1, 1, '2026-04-25', '12:15:00'),  -- Dasara, Telugu, 2D
    (2, 2, 2, 1, 1, '2026-04-25', '13:00:00'),  -- Kisi Ka Bhai Kisi Ki Jaan, Hindi, 2D, Standard
    (2, 2, 2, 1, 2, '2026-04-25', '16:10:00'),  -- ... 4K ATMOS
    (2, 3, 2, 1, 4, '2026-04-25', '20:20:00'),  -- ... 4K Dolby 7.1
    (3, 1, 2, 1, 5, '2026-04-25', '19:20:00'),  -- Tu Jhoothi Main Makkaar, Hindi, 2D, Dolby 7.1
    (3, 1, 2, 1, 5, '2026-04-25', '22:30:00'),  -- ...
    (4, 3, 3, 2, 6, '2026-04-25', '13:20:00');  -- Avatar: The Way of Water, English, 3D, Rajmouli 4K

INSERT INTO seat_categories (category_name) VALUES
    ('Normal'), ('Premium'), ('Recliner');

-- a few illustrative seats (not the full grid) on Audi 1
INSERT INTO seats (screen_id, seat_row, seat_number, seat_category_id) VALUES
    (1, 'A', 1, 1),
    (1, 'A', 2, 1),
    (1, 'F', 1, 2),
    (1, 'J', 1, 3);

-- pricing for the 12:15 PM Dasara show (show_id = 1)
INSERT INTO show_seat_pricing (show_id, seat_category_id, price) VALUES
    (1, 1, 180.00),
    (1, 2, 260.00),
    (1, 3, 450.00);

INSERT INTO users (name, email, phone) VALUES
    ('Arshad Noorain', 'arshadnoorain31@gmail.com', '9990001111'),
    ('Priya Sharma', 'priya.sharma@example.com', '9990002222');

INSERT INTO bookings (user_id, show_id, booking_datetime, total_amount, status) VALUES
    (1, 1, '2026-04-24 18:05:00', 440.00, 'CONFIRMED');

INSERT INTO booking_seats (booking_id, seat_id, price_paid) VALUES
    (1, 1, 180.00),   -- seat A1 (Normal)
    (1, 3, 260.00);   -- seat F1 (Premium)
