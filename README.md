# Movie & Event Ticket Booking System (Backend)

A Spring Boot REST API that manages shows, bookings and seat reservations, with temporary seat holds and double-booking prevention.

## Tech Stack
- **Language:** Java
- **Framework:** Spring Boot, Spring Data JPA (Hibernate)
- **Database:** PostgreSQL
- **Build & testing:** Maven, Postman

## Key Features
- **REST CRUD APIs** (GET, POST, PUT, PATCH, DELETE) for shows, bookings and seats
- **10-minute temporary seat holds** while a booking is Reserved
- **Double-booking prevention:** a seat that is Confirmed, or Reserved with a live hold, is refused with `409 Conflict`
- **Hold expiry:** a scheduled job (every minute) cancels reservations whose holds have all expired
- **Validation:** a show must have exactly one of `movieId` or `eventId` (`400 Bad Request`)
- **Consistent responses:** every endpoint returns a `ResponseBean` (`data`, `errorCode`, `errorDesc`) with proper HTTP status codes

## Database Schema
Three PostgreSQL tables (script in [`database/schema.sql`](BookingSystem/database/schema.sql)):

| Table | Purpose | Key columns |
|---|---|---|
| `show` | A scheduled movie or event session with 3 seat-category prices | `show_id`, `movie_id`, `event_id` |
| `booking` | A customer's reservation for a show | `booking_id`, `show_id` (FK), `booking_status` |
| `booking_seat` | One row per reserved seat | `booking_seat_id`, `booking_id` (FK), `hold_expires_at` |

`show` 1 → N `booking` 1 → N `booking_seat`

## API Endpoints
| Method | Endpoint | Description |
|---|---|---|
| POST / GET | `/show`, `/show/{id}` | Create and read shows |
| PUT / PATCH / DELETE | `/show/{id}` | Replace, update prices, delete |
| POST / GET | `/booking`, `/booking/{id}` | Create (starts as Reserved) and read bookings |
| PUT / PATCH / DELETE | `/booking/{id}` | Replace, change status (`Confirmed`, `Cancelled`), delete |
| POST / GET | `/booking_seat`, `/booking_seat/{id}` | Hold a seat, read seats |
| PUT / PATCH / DELETE | `/booking_seat/{id}` | Replace, update, delete |
| GET | `/booking_seat/taken/{showId}` | Seats currently taken for a show |

**Example: hold a seat**
```json
POST /booking_seat
{"bookingId": 1, "seatNumber": "E12", "seatCategory": "Prime_Plus", "seatPrice": 420}
```
Returns `201 Created` with a hold time 10 minutes ahead. Sending the same seat for another booking returns `409 Conflict`.

## Run Locally
1. Clone and open the folder that contains `pom.xml`:
   ```bash
   git clone https://github.com/sanjanardhopte/BookingSystem.git
   cd BookingSystem/BookingSystem
   ```
2. Create a PostgreSQL database, run `database/schema.sql`, and set `DB_URL`, `DB_USERNAME` and `DB_PASSWORD` (or edit `src/main/resources/application.properties`).
3. Start the app (runs on port 9088):
   ```bash
   ./mvnw spring-boot:run
   ```

## Limitations & Future Scope
- Two simultaneous requests for the same seat could both pass the availability check; row locking or a unique constraint would fix this
- Booking totals and seat prices are supplied by the client, not calculated by the server
- No authentication, and login and payment belong to other modules
- No automated tests yet