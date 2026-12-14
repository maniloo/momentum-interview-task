# Library Management API

Rails API used by library staff to manage books, borrow them to readers and return them.

## Running

```sh
docker compose up --build
```

Check: http://localhost:3000/up

## API

| Method   | Path                               | Body                                                                          |
|----------|------------------------------------|-------------------------------------------------------------------------------|
| `GET`    | `/books`                           | –                                                                             |
| `GET`    | `/books/:id`                       | –                                                                             |
| `POST`   | `/books`                           | `{"book": {"serial_number": "123456", "title": "Solaris", "author": "Stanisław Lem"}}` |
| `DELETE` | `/books/:id`                       | –                                                                             |
| `POST`   | `/borrowings`                      | `{"borrowing": {"book_id": 1, "reader_id": 1}}`                               |
| `POST`   | `/borrowings/:borrowing_id/return` | –                                                                             |

## Possible improvements

- **Component boundaries** – enforce with packwerk that components talk only through `public/`.
- **API versioning and docs** – `/api/v1` prefix and an OpenAPI spec generated from request specs (e.g. rswag).
- **Readers API** – manage readers through the API instead of the console.
- **Staff-friendly identifiers** – borrow by serial number and card number, return by book.
- **Soft delete** – keep a deleted book's borrowing history instead of cascading it away.
- **Overdue status** – mark borrowings past their due date as `overdue`.
- **Borrowing rules** – a limit of borrowings per reader and extending the due date.
- **Copies** – separate a title from its physical copies, so the library can own several copies of one book.
- **Idempotent reminders** – record sent reminders, so a retried or repeated Sidekiq job never sends a duplicate and a missed day is caught up.
- **Pagination** – paginate and filter `GET /books` (by status, title or author).
