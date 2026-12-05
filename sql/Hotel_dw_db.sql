create database dw_ranmal;
CREATE DATABASE IF NOT EXISTS dw_menara;
USE dw_menara;

-- ==========================================
-- 1. DIMENSION TABLES (Conformed & Specific)
-- ==========================================

-- Shared Conformed Dimension: Date
CREATE TABLE IF NOT EXISTS dim_date (
    date_key INT PRIMARY KEY,               -- Format: YYYYMMDD (e.g., 20250705)
    full_date DATE NOT NULL,
    year_num INT NOT NULL,
    quarter_num INT NOT NULL,
    month_num INT NOT NULL,
    month_name VARCHAR(20) NOT NULL,
    day_of_month INT NOT NULL,
    day_name VARCHAR(20) NOT NULL,
    is_weekend VARCHAR(10) NOT NULL         -- 'Weekend' or 'Weekday'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- POS Dimension: Menu Items & Modifiers
CREATE TABLE IF NOT EXISTS dim_menu_item (
    menu_item_key INT AUTO_INCREMENT PRIMARY KEY,
    menu_item VARCHAR(150) NOT NULL,
    modifier VARCHAR(150) NOT NULL,
    UNIQUE KEY uq_menu_mod (menu_item, modifier)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- POS Dimension: Order Service & Payment Channel
CREATE TABLE IF NOT EXISTS dim_pos_channel (
    pos_channel_key INT AUTO_INCREMENT PRIMARY KEY,
    daypart VARCHAR(50) NOT NULL,
    service_mode VARCHAR(50) NOT NULL,
    payment_type VARCHAR(50) NOT NULL,
    UNIQUE KEY uq_pos_chan (daypart, service_mode, payment_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Room Dimension: Room Types
CREATE TABLE IF NOT EXISTS dim_room_type (
    room_type_key INT AUTO_INCREMENT PRIMARY KEY,
    room_type_code VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Venue Dimension: Banquet Halls
CREATE TABLE IF NOT EXISTS dim_hall (
    hall_key INT AUTO_INCREMENT PRIMARY KEY,
    hall_code INT NOT NULL,
    hall_name VARCHAR(100) NOT NULL,
    UNIQUE KEY uq_hall (hall_code, hall_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Shared Conformed Dimension: Market Segment & Meal Plan
CREATE TABLE IF NOT EXISTS dim_booking_profile (
    profile_key INT AUTO_INCREMENT PRIMARY KEY,
    market_segment VARCHAR(100) NOT NULL,
    meal_plan VARCHAR(100) NOT NULL,
    booking_status VARCHAR(50) NOT NULL,
    UNIQUE KEY uq_profile (market_segment, meal_plan, booking_status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ==========================================
-- 2. FACT TABLES (Galaxy / Fact Constellation)
-- ==========================================

-- Fact 1: POS Restaurant & F&B Sales
CREATE TABLE IF NOT EXISTS fact_pos_sales (
    pos_fact_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    order_id VARCHAR(50) NOT NULL,
    date_key INT NOT NULL,
    menu_item_key INT NOT NULL,
    pos_channel_key INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    discount DECIMAL(10,2) NOT NULL,
    tax DECIMAL(10,2) NOT NULL,
    net_amount DECIMAL(10,2) NOT NULL,
    total_amount DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (date_key) REFERENCES dim_date(date_key),
    FOREIGN KEY (menu_item_key) REFERENCES dim_menu_item(menu_item_key),
    FOREIGN KEY (pos_channel_key) REFERENCES dim_pos_channel(pos_channel_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Fact 2: Room Reservations (Ranmal Hotel)
CREATE TABLE IF NOT EXISTS fact_room_bookings (
    room_fact_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    booking_id VARCHAR(50) NOT NULL,
    arrival_date_key INT NOT NULL,
    room_type_key INT NOT NULL,
    profile_key INT NOT NULL,
    no_of_adults INT NOT NULL,
    no_of_children INT NOT NULL,
    total_guests INT NOT NULL,
    no_of_weekend_nights INT NOT NULL,
    no_of_week_nights INT NOT NULL,
    total_nights INT NOT NULL,
    required_car_parking INT NOT NULL,
    avg_price_per_room DECIMAL(10,2) NOT NULL,
    total_room_revenue DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (arrival_date_key) REFERENCES dim_date(date_key),
    FOREIGN KEY (room_type_key) REFERENCES dim_room_type(room_type_key),
    FOREIGN KEY (profile_key) REFERENCES dim_booking_profile(profile_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Fact 3: Venue & Banquet Bookings (Menara Garden Hotel)
CREATE TABLE IF NOT EXISTS fact_venue_bookings (
    venue_fact_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    arrival_date_key INT NOT NULL,
    hall_key INT NOT NULL,
    profile_key INT NOT NULL,
    arrival_week_number INT NOT NULL,
    adults INT NOT NULL,
    children INT NOT NULL,
    babies INT NOT NULL,
    total_guests INT NOT NULL,
    is_canceled INT NOT NULL,
    FOREIGN KEY (arrival_date_key) REFERENCES dim_date(date_key),
    FOREIGN KEY (hall_key) REFERENCES dim_hall(hall_key),
    FOREIGN KEY (profile_key) REFERENCES dim_booking_profile(profile_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;



------------------
USE dw_menara;

DROP PROCEDURE IF EXISTS populate_dim_date;

DELIMITER $$
CREATE PROCEDURE populate_dim_date(IN start_date DATE, IN end_date DATE)
BEGIN
    DECLARE curr_date DATE;
    SET curr_date = start_date;

    WHILE curr_date <= end_date DO
        INSERT IGNORE INTO dim_date (
            date_key,
            full_date,
            year_num,
            quarter_num,
            month_num,
            month_name,
            day_of_month,
            day_name,
            is_weekend
        )
        VALUES (
            CAST(DATE_FORMAT(curr_date, '%Y%m%d') AS UNSIGNED),
            curr_date,
            YEAR(curr_date),
            QUARTER(curr_date),
            MONTH(curr_date),
            MONTHNAME(curr_date),
            DAY(curr_date),
            DAYNAME(curr_date),
            IF(DAYOFWEEK(curr_date) IN (1, 7), 'Weekend', 'Weekday')
        );
        SET curr_date = DATE_ADD(curr_date, INTERVAL 1 DAY);
    END WHILE;
END$$
DELIMITER ;

CALL populate_dim_date('2015-01-01', '2026-12-31');

-- Verify row count (should return 4383 rows)
SELECT COUNT(*) AS total_dates, MIN(date_key) AS min_date, MAX(date_key) AS max_date FROM dim_date;
