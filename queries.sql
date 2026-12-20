-- Query 1
-- Booking History
-- Show all booking records, including cancelled bookings.

SELECT b.id AS booking_id, u.name AS attendee_name, e.id AS event_id, e.title AS event_title, tickets_booked, total_price, status FROM bookings AS b
INNER JOIN events AS e ON e.id = b.event_id 
INNER JOIN users AS u ON u.id = b.attendee_id
ORDER BY b.id ASC;


-- Query 2
-- Events with No Booking History
-- List events that have never been booked, including events with only cancelled bookings.

SELECT id AS event_id, title, category FROM events AS e
WHERE NOT EXISTS(
  SELECT 1 FROM bookings AS b 
  WHERE b.event_id = e.id
)
ORDER BY e.id ASC;

-- Query 3
-- Available Tech Events
-- List tech events with available seats that start on or after the specified date and time.

SELECT id AS event_id, title, available_seats, price FROM events
WHERE category = 'tech' AND date >= TIMESTAMPTZ '2027-02-01 09:00:00+06' AND available_seats > 0
ORDER BY date ASC, id ASC;

-- Query 4
-- Ticket Sales and Revenue
-- Show only events with more than two confirmed bookings.

SELECT e.id AS event_id, title, COUNT(b.id) AS confirmed_bookings, SUM(b.tickets_booked) AS tickets_sold, SUM(b.total_price) AS revenue FROM events AS e
JOIN bookings AS b ON b.event_id = e.id
WHERE b.status = 'confirmed'
GROUP BY e.id, e.title
HAVING COUNT(b.id) > 2
ORDER BY revenue DESC, e.id ASC;