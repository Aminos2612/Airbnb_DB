USE amine_airbnb;

-- ======================================================================
-- PART A: TEST CASES (data integrity)
-- ======================================================================

-- TEST CASE 1: Verify that every completed booking has at least one payment
-- Expected: every row shows payment_count >= 1

SELECT b.id AS booking_id, b.status, COUNT(p.id) AS payment_count
FROM bookings b
LEFT JOIN payments p ON p.booking_id = b.id
WHERE b.status = 'completed'
GROUP BY b.id, b.status;


-- TEST CASE 2: Validate host→property→booking chain for data integrity
-- Expected: one row per booking (24), no NULL ids or names

SELECT b.id AS booking_id,
       g.id AS guest_id,
       p.id AS property_id,
       h.id AS host_id,
       u.name AS host_name
FROM bookings b
JOIN guests g ON b.guest_id = g.id
JOIN properties p ON b.property_id = p.id
JOIN hosts h ON p.host_id = h.id
JOIN users u ON h.user_id = u.id
ORDER BY b.id;


-- TEST CASE 3: Verify commission correctness relative to total price
-- Expected: one row per booking, no NULL fees, commission ~14% of total price

SELECT b.id AS booking_id,
       b.total_price,
       pc.guest_fee,
       pc.host_fee,
       (pc.guest_fee + pc.host_fee) AS total_commission,
       ROUND((pc.guest_fee + pc.host_fee) / b.total_price * 100, 1) AS commission_pct
FROM bookings b
JOIN platform_commissions pc ON pc.booking_id = b.id
ORDER BY b.id;


-- TEST CASE 4: Booking price matches nights x nightly price
-- Expected: 0 rows

SELECT b.id AS booking_id,
       b.total_price,
       DATEDIFF(b.checkout_date, b.checkin_date) * p.price_per_night AS expected_price
FROM bookings b
JOIN properties p ON p.id = b.property_id
WHERE b.total_price <> DATEDIFF(b.checkout_date, b.checkin_date) * p.price_per_night;


-- TEST CASE 5: Payments match the booking total
-- Expected: 0 rows

SELECT b.id AS booking_id, b.total_price, SUM(pay.amount) AS total_paid
FROM bookings b
JOIN payments pay ON pay.booking_id = b.id
GROUP BY b.id, b.total_price
HAVING SUM(pay.amount) <> b.total_price;


-- TEST CASE 6: No overlapping active bookings for the same property
-- Expected: 0 rows

SELECT b1.id AS booking_a, b2.id AS booking_b, b1.property_id
FROM bookings b1
JOIN bookings b2
  ON b1.property_id = b2.property_id
 AND b1.id < b2.id
 AND b1.checkin_date < b2.checkout_date
 AND b2.checkin_date < b1.checkout_date
WHERE b1.status <> 'cancelled'
  AND b2.status <> 'cancelled';


-- TEST CASE 7: Every review comes from a guest with a completed stay,
--              and reviewed_id is the host of the reviewed property
-- Expected: 0 rows

SELECT r.id AS review_id, r.reviewer_id, r.reviewed_id, r.property_id
FROM reviews r
JOIN properties p ON p.id = r.property_id
WHERE r.reviewed_id <> p.host_id
   OR NOT EXISTS (
        SELECT 1 FROM bookings b
        WHERE b.guest_id = r.reviewer_id
          AND b.property_id = r.property_id
          AND b.status = 'completed'
   );


-- TEST CASE 8: Calendar never shows a booked night as available
-- Expected: 0 rows

SELECT c.property_id, c.available_date, b.id AS booking_id
FROM calendars c
JOIN bookings b
  ON b.property_id = c.property_id
 AND c.available_date >= b.checkin_date
 AND c.available_date <  b.checkout_date
WHERE b.status <> 'cancelled'
  AND c.is_available = TRUE;


-- ======================================================================
-- PART B: BUSINESS & ANALYTICAL QUERIES
-- ======================================================================

-- Q1: Listings in a given city
SELECT p.id, p.title, p.type, p.price_per_night, u.name AS host_name
FROM properties p
JOIN hosts h ON h.id = p.host_id
JOIN users u ON u.id = h.user_id
WHERE p.city = 'Berlin'
ORDER BY p.price_per_night;


-- Q2: Top-rated property per city
WITH property_ratings AS (
    SELECT p.city, p.id AS property_id, p.title,
           ROUND(AVG(r.rating), 2) AS avg_rating,
           COUNT(r.id) AS review_count,
           RANK() OVER (PARTITION BY p.city ORDER BY AVG(r.rating) DESC) AS city_rank
    FROM properties p
    JOIN reviews r ON r.property_id = p.id
    GROUP BY p.city, p.id, p.title
)
SELECT city, property_id, title, avg_rating, review_count
FROM property_ratings
WHERE city_rank = 1
ORDER BY city;


-- Q3: Most profitable hosts (completed bookings, after the platform's host fee)
SELECT h.id AS host_id, u.name AS host_name,
       COUNT(b.id) AS completed_bookings,
       SUM(b.total_price) AS gross_revenue,
       SUM(b.total_price - pc.host_fee) AS net_payout
FROM hosts h
JOIN users u ON u.id = h.user_id
JOIN properties p ON p.host_id = h.id
JOIN bookings b ON b.property_id = p.id AND b.status = 'completed'
JOIN platform_commissions pc ON pc.booking_id = b.id
GROUP BY h.id, u.name
ORDER BY net_payout DESC;


-- Q4: Monthly platform revenue (commissions from completed bookings, by check-in month)
SELECT DATE_FORMAT(b.checkin_date, '%Y-%m') AS month,
       COUNT(b.id) AS bookings,
       SUM(pc.guest_fee + pc.host_fee) AS platform_revenue
FROM bookings b
JOIN platform_commissions pc ON pc.booking_id = b.id
WHERE b.status = 'completed'
GROUP BY DATE_FORMAT(b.checkin_date, '%Y-%m')
ORDER BY month;


-- Q5: Guest booking frequency
SELECT g.id AS guest_id, u.name AS guest_name,
       COUNT(b.id) AS total_bookings,
       SUM(b.status = 'completed') AS completed_stays,
       SUM(b.status = 'cancelled') AS cancellations
FROM guests g
JOIN users u ON u.id = g.user_id
LEFT JOIN bookings b ON b.guest_id = g.id
GROUP BY g.id, u.name
ORDER BY total_bookings DESC, guest_id;


-- Q6: Messaging activity per user
SELECT u.id AS user_id, u.name,
       (SELECT COUNT(*) FROM messages m WHERE m.sender_id = u.id)   AS sent,
       (SELECT COUNT(*) FROM messages m WHERE m.receiver_id = u.id) AS received
FROM users u
ORDER BY sent + received DESC, u.id;


-- Q7: Commission vs. host payout per booking
SELECT b.id AS booking_id, p.title, b.total_price,
       pc.guest_fee + pc.host_fee AS platform_commission,
       b.total_price - pc.host_fee AS host_payout
FROM bookings b
JOIN properties p ON p.id = b.property_id
JOIN platform_commissions pc ON pc.booking_id = b.id
WHERE b.status = 'completed'
ORDER BY b.id;


-- Q8: Availability check (properties with an available date in a given range)
SELECT p.id, p.title, p.city, c.available_date
FROM calendars c
JOIN properties p ON p.id = c.property_id
WHERE c.is_available = TRUE
  AND c.available_date BETWEEN '2025-01-01' AND '2025-01-31'
ORDER BY p.id, c.available_date;


-- Q9: Review rating distribution
SELECT rating, COUNT(*) AS reviews
FROM reviews
GROUP BY rating
ORDER BY rating DESC;
