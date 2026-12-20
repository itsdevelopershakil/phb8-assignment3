# EventHive — Event Management & Ticket Booking Database

> **B8A3 · Assignment 3 · Batch 8**  
> PostgreSQL Database Design & SQL Queries

## Project Overview

EventHive is a PostgreSQL database project for an event management and ticket booking system.

It manages users, events, and ticket bookings. Users can register as attendees or organizers. Organizers can create and manage events, while users can book tickets for events organized by someone else.

The database tracks available seats, booking history, ticket sales, and revenue. It also preserves cancelled bookings for historical records while excluding them from sales and revenue calculations.

This project demonstrates relational database design, primary and foreign keys, constraints, table relationships, and four essential SQL concepts: `INNER JOIN`, `NOT EXISTS`, `WHERE`, and `GROUP BY` with `HAVING`.

---

## Design Considerations

- The database consists of three tables: `users`, `events`, and `bookings`.
- A user can be an attendee or an organizer. The default role is attendee.
- An organizer can create multiple events, and each event belongs to exactly one organizer.
- Both attendees and organizers can book tickets, but an organizer cannot book their own event.
- Different events can have the same title, so event identification relies on the primary key.
- One user can book the same event multiple times.
- A booking must reserve at least one ticket.
- Event capacity must be positive, and available seats must remain between zero and total capacity.
- A confirmed booking reduces the available seats. Cancelling a booking restores those seats without deleting the booking record.
- Booking status can only be `confirmed` or `cancelled`.
- The total booking price is calculated using the ticket price at the time of booking. Later changes to an event's ticket price do not affect previous bookings.
- Monetary values use `NUMERIC(10,2)` to maintain two decimal places.
- Passwords are stored as hashes rather than plain text.
- All three tables have automatically populated `created_at` and `updated_at` timestamps.
- SQL keywords are written in uppercase, and table aliases are used to improve readability.

---

## Database Tables

### Users Table

Stores all registered users, including attendees and organizers.

**Attributes:**

- `id` — Primary key, auto-generated.
- `name` — Required user's name.
- `email` — Required and unique email address.
- `password` — Required hashed password.
- `role` — Either `attendee` or `organizer`; defaults to `attendee`.
- `created_at` — Automatically records the creation timestamp.
- `updated_at` — Automatically records the last update timestamp.

### Events Table

Stores event information created by organizers.

**Attributes:**

- `id` — Primary key, auto-generated.
- `title` — Required event title.
- `description` — Required event description.
- `category` — Required event category.
- `date` — Required event date and time (`TIMESTAMPTZ`).
- `location` — Required event location.
- `total_seats` — Required total capacity; must be greater than zero.
- `available_seats` — Required available capacity; must be between zero and total seats.
- `price` — Required ticket price; cannot be negative and supports two decimal places.
- `organizer_id` — Foreign key referencing `users(id)`.
- `created_at` — Automatically records the creation timestamp.
- `updated_at` — Automatically records the last update timestamp.

### Bookings Table

Stores ticket booking records and connects users with events.

**Attributes:**

- `id` — Primary key, auto-generated.
- `event_id` — Foreign key referencing `events(id)`.
- `attendee_id` — Foreign key referencing `users(id)`.
- `tickets_booked` — Required ticket quantity; must be greater than zero.
- `total_price` — Required booking total; cannot be negative.
- `status` — Either `confirmed` or `cancelled`; defaults to `confirmed`.
- `created_at` — Automatically records the creation timestamp.
- `updated_at` — Automatically records the last update timestamp.

---

## Table Relationships

| Relationship     | Forward | Reverse | Meaning                                                                                                                                    |
| ---------------- | :-----: | :-----: | ------------------------------------------------------------------------------------------------------------------------------------------ |
| User → Events    |   1:N   |   N:1   | An organizer can create zero or more events. Each event belongs to one organizer.                                                          |
| User → Bookings  |   1:N   |   N:1   | A user can make zero or more bookings. Each booking belongs to one user.                                                                   |
| Event → Bookings |   1:N   |   N:1   | An event can receive zero or more bookings. Each booking belongs to one event.                                                             |
| Users ↔ Events   |   M:N   |   M:N   | A user can book many events, and an event can have many users. The bookings table connects them and stores additional booking information. |

**Note:** The organizer relationship is separate from the attendee-event booking relationship. A user may organize events and also book events created by other organizers.

---

## ERD

[EventHive Database ERD](https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&viewer-ui=modern&highlight=0000ff&layers=1&nav=1&title=eventhive.drawio&dark=auto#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)

The ERD contains all three tables, their attributes, primary keys, foreign keys, constraints, and relationship cardinalities.

---

## queries.sql Explanation

All four SQL queries are written in the `queries.sql` file. Each query is labelled with a comment and uses the required PostgreSQL concepts.

### Query 1: INNER JOIN — Booking History

**Requirement:**

Show every booking with the attendee's name, event ID, event title, ticket quantity, original booking total, and booking status. Include cancelled bookings and order by booking ID in ascending order.

**Explanation:**

The bookings table is joined with the events table using `event_id` and with the users table using `attendee_id`. Both relationships use `INNER JOIN`.

Since every booking must reference a valid user and event through foreign keys, every booking record can be retrieved.

Both confirmed and cancelled bookings appear because no status filter is applied. The result is ordered by booking ID in ascending order.

### Query 2: NOT EXISTS — Events with No Booking History

**Requirement:**

Find events that have never received a booking. Events with only cancelled bookings must still be considered as having booking history.

**Explanation:**

The outer query checks each event against the bookings table using a correlated subquery.

`NOT EXISTS` returns an event only when no matching booking record exists for that event.

Cancelled bookings are also considered booking history. Therefore, an event with only cancelled bookings will not appear in the result.

The result is ordered by event ID in ascending order.

### Query 3: WHERE — Available Tech Events

**Requirement:**

Find tech events that have at least one available seat and start on or after February 1, 2027, at 09:00 AM Dhaka time.

**Explanation:**

The query uses three conditions with `WHERE` and `AND`:

- The event category must be `tech`.
- The event must start on or after the fixed cutoff `2027-02-01 09:00:00+06`.
- The event must have more than zero available seats.

The `TIMESTAMPTZ` data type is used for timezone-aware event dates and times.

The result is sorted by event date in ascending order, followed by event ID in ascending order.

### Query 4: GROUP BY and HAVING — Ticket Sales and Revenue

**Requirement:**

Show only events with more than two confirmed bookings. Display the event ID, title, number of confirmed bookings, total tickets sold, and revenue.

**Explanation:**

The bookings table is joined with the events table using `event_id`.

`WHERE` filters out cancelled bookings before grouping, ensuring that only confirmed bookings contribute to ticket sales and revenue.

`GROUP BY` groups the records by event ID and title. Grouping by event ID ensures that events with the same title remain separate.

The aggregate functions calculate:

- `COUNT(b.id)` — Total number of confirmed bookings.
- `SUM(b.tickets_booked)` — Total number of tickets sold.
- `SUM(b.total_price)` — Total revenue from confirmed bookings.

`HAVING` filters the grouped results to include only events with more than two confirmed bookings.

Finally, the results are ordered by revenue in descending order. If two events have the same revenue, the event with the smaller ID appears first.

---

## Key Features

- Three-table relational database design.
- Primary keys and foreign keys to maintain valid relationships.
- CHECK constraints for roles, booking statuses, ticket quantities, seat availability, and prices.
- Unique email addresses for user accounts.
- Automatic timestamps for record creation and updates.
- Timezone-aware event scheduling.
- Booking history that preserves cancelled records.
- Seat availability management when bookings are confirmed or cancelled.
- Original booking totals preserved when event ticket prices change.
- Four PostgreSQL queries demonstrating joins, existence checks, filtering, grouping, and aggregate functions.

---

## Viva Video

**Video Submission:** [Interview Videos](https://drive.google.com/drive/folders/1QhQYcO2rgCN6jz0hz0f8Ku5IWHVK491j?usp=sharing)

The viva video covers all four required questions:

1. What is a Primary Key?
2. What is a Foreign Key?
3. What is the difference between WHERE and HAVING?
4. What is the difference between INNER JOIN and LEFT JOIN?

Each answer is explained in my own words, following the assignment instructions.

---

## Conclusion

EventHive demonstrates how a relational database can be designed to manage events, users, and ticket bookings while maintaining data integrity through keys and constraints.

The project also demonstrates how PostgreSQL queries can generate meaningful reports, including complete booking history, events without booking records, available tech events, and confirmed ticket sales and revenue.
