-- GoRide relational schema (3NF) - see SRS Section 7
CREATE TABLE app_user (
  user_id SERIAL PRIMARY KEY,
  full_name VARCHAR(100) NOT NULL,
  email VARCHAR(150) NOT NULL UNIQUE,
  phone VARCHAR(20),
  password_hash VARCHAR(255) NOT NULL,
  role VARCHAR(10) NOT NULL CHECK (role IN ('PASSENGER','DRIVER','ADMIN')),
  created_at TIMESTAMP NOT NULL DEFAULT NOW()
);
CREATE TABLE passenger (
  passenger_id SERIAL PRIMARY KEY,
  user_id INT NOT NULL UNIQUE REFERENCES app_user(user_id)
);
CREATE TABLE driver (
  driver_id SERIAL PRIMARY KEY,
  user_id INT NOT NULL UNIQUE REFERENCES app_user(user_id),
  license_no VARCHAR(50) NOT NULL,
  approval_status VARCHAR(10) NOT NULL DEFAULT 'PENDING' CHECK (approval_status IN ('PENDING','APPROVED','REJECTED')),
  availability VARCHAR(12) NOT NULL DEFAULT 'UNAVAILABLE' CHECK (availability IN ('AVAILABLE','UNAVAILABLE'))
);
CREATE TABLE vehicle_type (
  type_id SERIAL PRIMARY KEY,
  name VARCHAR(50) NOT NULL,
  base_fare NUMERIC(8,2) NOT NULL,
  per_km_rate NUMERIC(8,2) NOT NULL,
  per_minute_rate NUMERIC(8,2) NOT NULL
);
CREATE TABLE vehicle (
  vehicle_id SERIAL PRIMARY KEY,
  driver_id INT NOT NULL REFERENCES driver(driver_id),
  type_id INT NOT NULL REFERENCES vehicle_type(type_id),
  plate_no VARCHAR(20) NOT NULL UNIQUE,
  model VARCHAR(60),
  approval_status VARCHAR(10) NOT NULL DEFAULT 'PENDING' CHECK (approval_status IN ('PENDING','APPROVED','REJECTED'))
);
CREATE TABLE document (
  document_id SERIAL PRIMARY KEY,
  driver_id INT NOT NULL REFERENCES driver(driver_id),
  vehicle_id INT REFERENCES vehicle(vehicle_id),
  doc_type VARCHAR(40) NOT NULL,
  file_url VARCHAR(255) NOT NULL,
  review_status VARCHAR(10) NOT NULL DEFAULT 'PENDING'
);
CREATE TABLE ride_request (
  request_id SERIAL PRIMARY KEY,
  passenger_id INT NOT NULL REFERENCES passenger(passenger_id),
  type_id INT NOT NULL REFERENCES vehicle_type(type_id),
  pickup_lat NUMERIC(9,6) NOT NULL, pickup_lng NUMERIC(9,6) NOT NULL, pickup_address VARCHAR(255),
  dest_lat NUMERIC(9,6) NOT NULL, dest_lng NUMERIC(9,6) NOT NULL, dest_address VARCHAR(255),
  estimated_fare NUMERIC(8,2),
  estimated_eta INT,
  status VARCHAR(15) NOT NULL DEFAULT 'REQUESTED'
    CHECK (status IN ('REQUESTED','SEARCHING','DRIVER_OFFERED','MATCHED','UNMATCHED','CANCELLED')),
  created_at TIMESTAMP NOT NULL DEFAULT NOW()
);
CREATE TABLE driver_offer (
  offer_id SERIAL PRIMARY KEY,
  request_id INT NOT NULL REFERENCES ride_request(request_id),
  driver_id INT NOT NULL REFERENCES driver(driver_id),
  status VARCHAR(10) NOT NULL DEFAULT 'OFFERED' CHECK (status IN ('OFFERED','ACCEPTED','REJECTED','EXPIRED')),
  offered_at TIMESTAMP NOT NULL DEFAULT NOW(),
  responded_at TIMESTAMP
);
CREATE TABLE trip (
  trip_id SERIAL PRIMARY KEY,
  request_id INT NOT NULL UNIQUE REFERENCES ride_request(request_id),
  driver_id INT NOT NULL REFERENCES driver(driver_id),
  status VARCHAR(10) NOT NULL DEFAULT 'MATCHED' CHECK (status IN ('MATCHED','ARRIVED','STARTED','COMPLETED')),
  started_at TIMESTAMP,
  ended_at TIMESTAMP,
  distance_km NUMERIC(8,2),
  final_fare NUMERIC(8,2)
);
CREATE TABLE payment (
  payment_id SERIAL PRIMARY KEY,
  trip_id INT NOT NULL UNIQUE REFERENCES trip(trip_id),
  amount NUMERIC(8,2) NOT NULL,
  method VARCHAR(5) NOT NULL CHECK (method IN ('CASH','CARD')),
  status VARCHAR(10) NOT NULL DEFAULT 'PENDING' CHECK (status IN ('PENDING','SUCCESS','FAILED')),
  provider_ref VARCHAR(100),
  paid_at TIMESTAMP
);
CREATE TABLE receipt (
  receipt_id SERIAL PRIMARY KEY,
  payment_id INT NOT NULL UNIQUE REFERENCES payment(payment_id),
  issue_date TIMESTAMP NOT NULL DEFAULT NOW()
);
CREATE TABLE rating (
  rating_id SERIAL PRIMARY KEY,
  trip_id INT NOT NULL UNIQUE REFERENCES trip(trip_id),
  score INT NOT NULL CHECK (score BETWEEN 1 AND 5),
  feedback TEXT
);
CREATE TABLE complaint (
  complaint_id SERIAL PRIMARY KEY,
  trip_id INT NOT NULL REFERENCES trip(trip_id),
  filed_by INT NOT NULL REFERENCES app_user(user_id),
  description TEXT NOT NULL,
  status VARCHAR(12) NOT NULL DEFAULT 'OPEN' CHECK (status IN ('OPEN','UNDER_REVIEW','RESOLVED')),
  resolution TEXT,
  resolved_by INT REFERENCES app_user(user_id)
);
CREATE TABLE notification (
  notification_id SERIAL PRIMARY KEY,
  user_id INT NOT NULL REFERENCES app_user(user_id),
  message VARCHAR(255) NOT NULL,
  is_read BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMP NOT NULL DEFAULT NOW()
);
