DROP TABLE stg_pos_transactions;
DROP DATABASE stg_menara;
CREATE DATABASE IF NOT EXISTS stg_menara;
USE stg_menara;

-- 1. POS TRANSACTIONS

CREATE TABLE IF NOT EXISTS stg_pos_transactions (
    stg_row_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    order_id VARCHAR(100),
    store_id VARCHAR(100),
    transaction_datetime VARCHAR(100),
    business_day VARCHAR(50),
    daypart VARCHAR(100),
    service_mode VARCHAR(100),
    menu_item VARCHAR(255),
    modifier VARCHAR(255),
    quantity VARCHAR(50),
    unit_price VARCHAR(50),
    discount VARCHAR(50),
    tax VARCHAR(50),
    total_amount VARCHAR(50),
    payment_type VARCHAR(100),
    source_file VARCHAR(255),
    loaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_pos_order (order_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- 2. ROOM RESERVATIONS
CREATE TABLE IF NOT EXISTS stg_room_bookings (
    stg_row_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    Booking_ID VARCHAR(100),
    no_of_adults VARCHAR(50),
    no_of_children VARCHAR(50),
    no_of_weekend_nights VARCHAR(50),
    no_of_week_nights VARCHAR(50),
    type_of_meal_plan VARCHAR(100),
    required_car_parking_space VARCHAR(50),
    room_type_reserved VARCHAR(100),
    lead_time VARCHAR(50),
    arrival_year VARCHAR(50),
    arrival_month VARCHAR(50),
    arrival_date VARCHAR(50),
    market_segment_type VARCHAR(100),
    repeated_guest VARCHAR(50),
    no_of_previous_cancellations VARCHAR(50),
    no_of_previous_bookings_not_canceled VARCHAR(50),
    avg_price_per_room VARCHAR(50),
    no_of_special_requests VARCHAR(50),
    booking_status VARCHAR(100),
    source_file VARCHAR(255),
    loaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_room_booking (Booking_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- 3. VENUE BOOKING DEMAND
CREATE TABLE IF NOT EXISTS stg_venue_bookings (
    stg_row_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    hotel VARCHAR(100),
    is_canceled VARCHAR(50),
    lead_time VARCHAR(50),
    arrival_date_year VARCHAR(50),
    arrival_date_month VARCHAR(50),
    arrival_date_week_number VARCHAR(50),
    arrival_date_day_of_month VARCHAR(50),
    stays_in_weekend_nights VARCHAR(50),
    stays_in_week_nights VARCHAR(50),
    adults VARCHAR(50),
    children VARCHAR(50),
    babies VARCHAR(50),
    meal VARCHAR(100),
    country VARCHAR(100),
    market_segment VARCHAR(100),
    distribution_channel VARCHAR(100),
    is_repeated_guest VARCHAR(50),
    previous_cancellations VARCHAR(50),
    previous_bookings_not_canceled VARCHAR(50),
    reserved_room_type VARCHAR(100),
    assigned_room_type VARCHAR(100),
    booking_changes VARCHAR(50),
    deposit_type VARCHAR(100),
    agent VARCHAR(100),
    company VARCHAR(100),
    days_in_waiting_list VARCHAR(50),
    customer_type VARCHAR(100),
    adr VARCHAR(50),
    required_car_parking_spaces VARCHAR(50),
    total_of_special_requests VARCHAR(50),
    reservation_status VARCHAR(100),
    reservation_status_date VARCHAR(50),
    source_file VARCHAR(255),
    loaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_online_hotel (hotel),
    INDEX idx_online_status (reservation_status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;


-- VERIFY TABLES
SHOW TABLES;

-- CHECK TABLE STRUCTURES
DESCRIBE stg_pos_transactions;
DESCRIBE stg_room_bookings;
DESCRIBE stg_online_bookings;
