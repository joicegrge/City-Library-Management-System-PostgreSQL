-- ============================================================
-- PART 1 – DATABASE TABLE CREATION
-- This section creates the tables used by the library system.
-- ============================================================

-- Members stores one record for each person who can borrow books.
CREATE TABLE IF NOT EXISTS members (
    -- member_id uniquely identifies each member; SERIAL generates its value automatically.
    member_id SERIAL,
    -- The member's name is required and can contain up to 100 characters.
    name VARCHAR(100) NOT NULL,
    -- The member's email is required and must be different for every member.
    email VARCHAR(150) NOT NULL,
    -- The date the member joined is required.
    joined_on DATE NOT NULL,
    -- The primary key makes member_id the unique identifier for each row.
    CONSTRAINT members_pkey PRIMARY KEY (member_id),
    -- The unique constraint prevents two members from using the same email address.
    CONSTRAINT members_email_key UNIQUE (email)
);

-- Books stores one record for each title held by the library.
CREATE TABLE IF NOT EXISTS books (
    -- book_id uniquely identifies each book; SERIAL generates its value automatically.
    book_id SERIAL,
    -- The book's title is required and can contain up to 200 characters.
    title VARCHAR(200) NOT NULL,
    -- The author's name is required and can contain up to 150 characters.
    author VARCHAR(150) NOT NULL,
    -- The year the book was published; this value is optional.
    published_year INTEGER,
    -- The number of copies is required.
    copies INTEGER NOT NULL,
    -- The primary key makes book_id the unique identifier for each row.
    CONSTRAINT books_pkey PRIMARY KEY (book_id),
    -- The check constraint allows zero or more copies, but never a negative number.
    CONSTRAINT books_copies_check CHECK (copies >= 0)
);

-- Loans records which members borrow which books and when they are returned.
-- It is created after members and books because its foreign keys reference them.
CREATE TABLE IF NOT EXISTS loans (
    -- loan_id uniquely identifies each loan; SERIAL generates its value automatically.
    loan_id SERIAL,
    -- member_id is required and identifies the member who borrowed the book.
    member_id INTEGER NOT NULL,
    -- book_id is required and identifies the borrowed book.
    book_id INTEGER NOT NULL,
    -- The date the loan began is required.
    loan_date DATE NOT NULL,
    -- The return date is optional and remains NULL while the book has not been returned.
    return_date DATE NULL,
    -- The primary key makes loan_id the unique identifier for each row.
    CONSTRAINT loans_pkey PRIMARY KEY (loan_id),
    -- This foreign key requires member_id to match an existing member.
    CONSTRAINT loans_member_id_fkey FOREIGN KEY (member_id)
        REFERENCES members (member_id),
    -- This foreign key requires book_id to match an existing book.
    CONSTRAINT loans_book_id_fkey FOREIGN KEY (book_id)
        REFERENCES books (book_id)
);

-- ============================================================
-- PART 2 – INSERT SAMPLE RECORDS
-- ============================================================

-- Insert members first so each loan can reference an existing member.
-- The email address is unique, so this check avoids adding the same member again.
INSERT INTO members (name, email, joined_on)
SELECT new_member.name, new_member.email, new_member.joined_on
FROM (VALUES
    ('Ananya Menon', 'ananya@example.com', DATE '2024-01-10'),
    ('Rahul Nair',   'rahul@example.com',  DATE '2024-02-15'),
    ('Priya Thomas', 'priya@example.com',  DATE '2024-03-20'),
    ('Arjun Kumar',  'arjun@example.com',  DATE '2024-04-05'),
    ('Meera Joseph', 'meera@example.com',  DATE '2024-05-12')
) AS new_member(name, email, joined_on)
WHERE NOT EXISTS (
    SELECT 1
    FROM members AS existing_member
    WHERE existing_member.email = new_member.email
);

-- Insert books before loans so each loan can reference an existing book.
-- The title and author together are used to avoid adding these sample books again.
INSERT INTO books (title, author, published_year, copies)
SELECT new_book.title, new_book.author, new_book.published_year, new_book.copies
FROM (VALUES
    ('The Alchemist', 'Paulo Coelho',       1988, 5),
    ('Wings of Fire', 'A.P.J. Abdul Kalam', 1999, 4),
    ('Atomic Habits', 'James Clear',         2018, 6),
    ('The Guide',     'R.K. Narayan',        1958, 3),
    ('Ikigai',        'Hector Garcia',       2016, 4)
) AS new_book(title, author, published_year, copies)
WHERE NOT EXISTS (
    SELECT 1
    FROM books AS existing_book
    WHERE existing_book.title = new_book.title
      AND existing_book.author = new_book.author
);

-- Loans are inserted only after members and books exist.
-- Their foreign keys connect each loan to the matching member_id and book_id.
-- A NULL return_date means the member has not yet returned the book.
-- NOT EXISTS checks the member, book, and loan date so rerunning this section
-- does not create a duplicate loan record.
INSERT INTO loans (member_id, book_id, loan_date, return_date)
SELECT member.member_id,
       book.book_id,
       new_loan.loan_date,
       new_loan.return_date
FROM (VALUES
    ('ananya@example.com', 'The Alchemist', DATE '2026-11-01', NULL::DATE),
    ('ananya@example.com', 'Wings of Fire', DATE '2026-11-05', NULL::DATE),
    ('rahul@example.com',  'Atomic Habits', DATE '2026-11-10', NULL::DATE),
    ('rahul@example.com',  'The Guide',     DATE '2026-11-12', DATE '2026-11-20'),
    ('priya@example.com',  'Ikigai',        DATE '2026-11-15', NULL::DATE),
    ('arjun@example.com',  'The Alchemist', DATE '2026-11-18', DATE '2026-11-25'),
    ('meera@example.com',  'Wings of Fire', DATE '2026-11-22', NULL::DATE)
) AS new_loan(member_email, book_title, loan_date, return_date)
JOIN members AS member
    ON member.email = new_loan.member_email
JOIN books AS book
    ON book.title = new_loan.book_title
WHERE NOT EXISTS (
    SELECT 1
    FROM loans AS existing_loan
    WHERE existing_loan.member_id = member.member_id
      AND existing_loan.book_id = book.book_id
      AND existing_loan.loan_date = new_loan.loan_date
);

-- ============================================================
-- PART 3 – LIST CURRENTLY BORROWED BOOKS
-- ============================================================

-- INNER JOIN returns only loans that match an existing member and book.
-- The foreign keys loans.member_id and loans.book_id connect all three tables.
-- IS NULL selects loans whose return_date has not been recorded, so the book
-- is still currently borrowed.
-- DESC sorts by date from newest to oldest, placing the newest loan first.
SELECT
    members.name AS member_name,
    books.title AS book_title,
    loans.loan_date AS loan_date
FROM loans
INNER JOIN members
    ON loans.member_id = members.member_id
INNER JOIN books
    ON loans.book_id = books.book_id
WHERE loans.return_date IS NULL
ORDER BY loans.loan_date DESC;

-- ============================================================
-- PART 4 – LOAN COUNT PER MEMBER
-- ============================================================

-- INNER JOIN pairs each member with their loan records using member_id.
-- It includes members who have at least one matching loan.
-- COUNT() counts the non-NULL loan_id values for each member.
-- GROUP BY is required to calculate one count for each distinct member.
-- WHERE filters individual rows before grouping; HAVING filters grouped results
-- after aggregate calculations such as COUNT() have been made.
-- HAVING keeps only members whose loan count is greater than one.
-- Sorting by total_loans in descending order shows the highest counts first.
SELECT
    members.name AS member_name,
    COUNT(loans.loan_id) AS total_loans
FROM members
INNER JOIN loans
    ON members.member_id = loans.member_id
GROUP BY members.member_id, members.name
HAVING COUNT(loans.loan_id) > 1
ORDER BY total_loans DESC;

-- ============================================================
-- PART 5 – RELATIONSHIP EXPLANATION
-- ============================================================
-- A member can borrow multiple books over time, and each book can be
-- borrowed by different members over time. This creates a many-to-many
-- (M:N) relationship between members and books.
--
-- The separate loans table acts as a junction table to resolve this
-- many-to-many relationship. It stores member_id and book_id as foreign
-- keys, along with loan_date and return_date.
--
-- Each row in loans represents one borrowing transaction. A NULL
-- return_date indicates that the book has not yet been returned.
