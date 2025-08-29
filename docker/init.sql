
CREATE SCHEMA IF NOT EXISTS hotel_booking;
SET search_path TO hotel_booking, public;
-- Создание таблиц
CREATE TABLE IF NOT EXISTS users (
    id BIGSERIAL PRIMARY KEY,
    username VARCHAR(255) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL
);

CREATE TABLE IF NOT EXISTS hotels (
    id BIGSERIAL PRIMARY KEY,
    hotelname VARCHAR(255) NOT NULL,
    title VARCHAR(255) NOT NULL,
    city VARCHAR(255) NOT NULL,
    address VARCHAR(255) NOT NULL,
    distance_from_centre DOUBLE PRECISION NOT NULL,
    rating DOUBLE PRECISION NOT NULL,
    number_of_ratings BIGINT NOT NULL
);

CREATE TABLE IF NOT EXISTS rooms (
    id BIGSERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description VARCHAR(255),
    number BIGINT NOT NULL,
    cost BIGINT NOT NULL,
    max_occupancy BIGINT NOT NULL,
    hotel_id BIGINT NOT NULL,
    FOREIGN KEY (hotel_id) REFERENCES hotels(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS bookings (
    id BIGSERIAL PRIMARY KEY,
    arrival_date DATE NOT NULL,
    departure_date DATE NOT NULL,
    room_id BIGINT NOT NULL,
    user_id BIGINT NOT NULL,
    FOREIGN KEY (room_id) REFERENCES rooms(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS unavailable_dates (
    id BIGSERIAL PRIMARY KEY,
    arrival_date DATE NOT NULL,
    departure_date DATE NOT NULL,
    room_id BIGINT NOT NULL,
    FOREIGN KEY (room_id) REFERENCES rooms(id) ON DELETE CASCADE
);
CREATE TYPE hotel_booking.role_type AS ENUM ('ROLE_USER', 'ROLE_ADMIN');

-- Модифицируем таблицу authorities
CREATE TABLE IF NOT EXISTS authorities (
    id BIGSERIAL PRIMARY KEY,
    authority VARCHAR(255) NOT NULL,
    user_id BIGINT NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Заполнение hotels
INSERT INTO hotels (hotelname, title, city, address, distance_from_centre, rating, number_of_ratings) VALUES
('Grand Plaza', 'Luxury hotel in city center', 'New York', '123 Broadway', 0.5, 4.8, 1250),
('Sunset Resort', 'Beachfront paradise', 'Miami', '456 Ocean Drive', 2.1, 4.6, 980),
('Mountain View', 'Cozy retreat in the mountains', 'Denver', '789 Alpine St', 5.3, 4.4, 750);

INSERT INTO users (username, password, email) VALUES
('john', '$2a$10$N9qo8uLOickgx2ZMRZoMy.Mrq4ZJXCPrZoJ0JYhR3z6V7tTJ1DcC', 'john@example.com'),  -- хеш для john01
('alice', '$2a$10$Xp6D5YrR3EzjJ7U9lWQn0eYz4vT1B2C3D4E5F6G7H8I9J0K1L2M3N4O5P', 'alice@example.com'),  -- хеш для alice01
('bob', '$2a$10$AbCdEfGhIjKlMnOpQrStUvWxYz0123456789aBcDeFgHiJkLmNoPq', 'bob@example.com');  -- хеш для bob01

-- Заполнение authorities (roles)
INSERT INTO authorities (authority, user_id) VALUES
('ROLE_ADMIN', (SELECT id FROM users WHERE username = 'john')),
('ROLE_USER', (SELECT id FROM users WHERE username = 'alice')),
('ROLE_USER', (SELECT id FROM users WHERE username = 'bob'));

-- Заполнение rooms
INSERT INTO rooms (title, description, number, cost, max_occupancy, hotel_id) VALUES
('Deluxe Suite', 'Spacious suite with city view', 101, 25000, 2, (SELECT id FROM hotels WHERE hotelname = 'Grand Plaza')),
('Standard Room', 'Comfortable room for singles', 205, 15000, 1, (SELECT id FROM hotels WHERE hotelname = 'Sunset Resort')),
('Family Room', 'Large room for families', 302, 35000, 4, (SELECT id FROM hotels WHERE hotelname = 'Mountain View'));

---- Заполнение unavailable_dates
--INSERT INTO unavailable_dates (arrival_date, departure_date, room_id) VALUES
--('2023-12-15', '2023-12-20', (SELECT id FROM rooms WHERE number = 101)),
--('2023-12-25', '2023-12-31', (SELECT id FROM rooms WHERE number = 205)),
--('2024-01-05', '2024-01-10', (SELECT id FROM rooms WHERE number = 302));

-- Заполнение bookings
INSERT INTO bookings (arrival_date, departure_date, room_id, user_id) VALUES
('2023-12-10', '2023-12-15', (SELECT id FROM rooms WHERE number = 101), (SELECT id FROM users WHERE username = 'john')),
('2023-12-20', '2023-12-25', (SELECT id FROM rooms WHERE number = 205), (SELECT id FROM users WHERE username = 'alice')),
('2024-01-01', '2024-01-05', (SELECT id FROM rooms WHERE number = 302), (SELECT id FROM users WHERE username = 'bob'));

-- Затем помечаем эти даты как недоступные (на основе бронирований)
INSERT INTO unavailable_dates (arrival_date, departure_date, room_id)
SELECT arrival_date, departure_date, room_id FROM bookings;