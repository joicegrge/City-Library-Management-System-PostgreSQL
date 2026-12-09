# City Library Management System – PostgreSQL

## Project Overview

The City Library Management System is a relational database project developed using PostgreSQL. It demonstrates database design, table relationships, sample data insertion, SQL joins, aggregate functions, and query filtering.

The system manages library members, books, and borrowing transactions.

## Technologies Used

- PostgreSQL
- pgAdmin 4
- SQL

## Database Schema

The project contains three tables:

### 1. Members

| Column    | Data Type    | Description             |
| --------- | ------------ | ----------------------- |
| member_id | SERIAL       | Primary key             |
| name      | VARCHAR(100) | Member name             |
| email     | VARCHAR(150) | Unique email address    |
| joined_on | DATE         | Membership joining date |

### 2. Books

| Column         | Data Type    | Description          |
| -------------- | ------------ | -------------------- |
| book_id        | SERIAL       | Primary key          |
| title          | VARCHAR(200) | Book title           |
| author         | VARCHAR(150) | Author name          |
| published_year | INTEGER      | Publication year     |
| copies         | INTEGER      | Available copy count |

### 3. Loans

| Column      | Data Type | Description                       |
| ----------- | --------- | --------------------------------- |
| loan_id     | SERIAL    | Primary key                       |
| member_id   | INTEGER   | Foreign key referencing Members   |
| book_id     | INTEGER   | Foreign key referencing Books     |
| loan_date   | DATE      | Borrowing date                    |
| return_date | DATE      | Return date; NULL if not returned |

## Relationship Between Tables

The Members and Books tables have a **many-to-many (M:N) relationship**.

The Loans table acts as a junction table that connects members and books.

- One member can borrow multiple books.
- One book can be borrowed by different members over time.
- Each loan record represents one borrowing transaction.
- A NULL return_date indicates that the book has not yet been returned.

## Sample Data

The project includes:

- 5 library members
- 5 books
- 7 loan records

## SQL Queries Implemented

### Part 1 – Table Creation

- Created Members, Books, and Loans tables.
- Applied primary key and foreign key constraints.
- Used NOT NULL, UNIQUE, and CHECK constraints.

### Part 2 – Sample Data Insertion

- Inserted sample member records.
- Inserted sample book records.
- Inserted borrowing transactions with appropriate foreign key references.

### Part 3 – Currently Borrowed Books

Retrieved books that have not yet been returned using:

- INNER JOIN
- IS NULL
- ORDER BY DESC

Displayed member name, book title, and loan date, with the newest loans first.

### Part 4 – Loan Count Per Member

Calculated the number of loans per member using:

- COUNT()
- GROUP BY
- HAVING

Displayed only members who have taken more than one loan.

### Part 5 – Relationship Explanation

Explained why a separate Loans table is required and how it resolves the many-to-many relationship between Members and Books.

## Project Structure

```
City_Library_Management_System/
│
├── city_library_management_system.sql
├── README.md
│
└── screenshots/
    ├── 01_table_creation_execution.png
    ├── 02_table_verification.png
    ├── 03_table_structure_verification.png
    ├── 04_sample_data_verification.png
    ├── 05_currently_borrowed_books.png
    └── 06_member_loan_count.png
```

## How to Run

1. Install PostgreSQL and pgAdmin 4.
2. Create a database named `city_library_db`.
3. Open Query Tool for that database.
4. Open `city_library_management_system.sql`.
5. Execute the SQL sections in order, from Part 1 to Part 5.
6. Run the verification and assessment queries to view the results.

**Note:** The sample inserts use duplicate checks so they can be safely rerun without duplicating the sample records.

## Key Concepts Learned

- Relational database design
- Primary and foreign keys
- Database constraints
- Many-to-many relationships
- Junction tables
- INSERT and SELECT statements
- INNER JOIN
- NULL handling
- Aggregate functions
- GROUP BY and HAVING
- ORDER BY

## Author

**Joice George**

GitHub: [joicegrge](https://github.com/joicegrge)
