CREATE TABLE IF NOT EXISTS show (
  show_id SERIAL PRIMARY KEY,
  movie_id INT,
  event_id INT,
  screen_id INT,
  show_date DATE,
  show_time TIME,
  recliner_price DECIMAL(10,2),
  prime_plus_price DECIMAL(10,2),
  prime_price DECIMAL(10,2)
);

CREATE TABLE IF NOT EXISTS booking (
  booking_id SERIAL PRIMARY KEY,
  user_id INT NOT NULL,
  show_id INT REFERENCES show(show_id),
  booking_datetime TIMESTAMP DEFAULT NOW(),
  booking_status VARCHAR(20) DEFAULT 'Reserved',
  total_amount DECIMAL(10,2)
);

CREATE TABLE IF NOT EXISTS booking_seat (
  booking_seat_id SERIAL PRIMARY KEY,
  booking_id INT REFERENCES booking(booking_id),
  seat_number VARCHAR(10),
  seat_category VARCHAR(20),
  seat_price DECIMAL(10,2),
  hold_expires_at TIMESTAMP
);