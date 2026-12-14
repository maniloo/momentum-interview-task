# Library Management API – Requirements

An API used by library staff to track and update the status of books owned by the library and their borrowings.

## Domain

### Book
- Serial number – unique, six-digit number.
- Title.
- Author.
- Borrowing status – whether the book is currently borrowed, when it was borrowed and by whom.

### Reader
- Library card number – unique, six-digit number.
- Name.
- Email – unique address.

### Borrowing
- Links a book with a reader.
- Borrow date.
- Due date – 30 days after the borrow date.
- Return date – empty while the book is still borrowed.

## Functional requirements

A library employee can:

1. Add a new book.
2. Delete a book.
3. Retrieve a list of all books, each with information whether it is currently available or borrowed.
4. Retrieve a specific book together with the full history of its borrowings (borrow date, return date, reader's data).
5. Borrow a book (to a reader).
6. Return a book.

## Business rules

- Each book is borrowed for 30 days.
- A book can be borrowed by at most one reader at a time.

## Email reminders

The reader receives return reminders for each active borrowing:

- 3 days before the due date,
- on the due date.

Real emails do not need to be sent – logging the email payload or providing a mailer preview is sufficient.

## Out of scope

- User authentication and authorization.
