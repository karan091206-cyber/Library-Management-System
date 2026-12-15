-- ============================================================================
-- LIBRARY MANAGEMENT SYSTEM - COMPLETE MYSQL 8.0+ SOURCE SCRIPT (PHASES 1-4)
-- Student Name : Karandeep Singh
-- Roll Number  : 2510993822
-- Section      : G14
-- ============================================================================

DROP DATABASE IF EXISTS library_management_system;
CREATE DATABASE library_management_system
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;
USE library_management_system;

-- ============================================================================
-- PART 1: PHASE 2 & 3 - NORMALIZED 11-TABLE RELATIONAL SCHEMA (BCNF)
-- Created in strict parent-to-child foreign-key dependency order
-- ============================================================================

-- 1. Category
CREATE TABLE Category (
    CategoryID   INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    CategoryName VARCHAR(100) NOT NULL UNIQUE,
    Description  VARCHAR(500)
) ENGINE=InnoDB;

-- 2. Publisher
CREATE TABLE Publisher (
    PublisherID   INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    PublisherName VARCHAR(150) NOT NULL,
    Email         VARCHAR(254),
    Phone         VARCHAR(25),
    AddressLine   VARCHAR(200),
    City          VARCHAR(80),
    State         VARCHAR(80),
    PostalCode    VARCHAR(20)
) ENGINE=InnoDB;

-- 3. Member
CREATE TABLE Member (
    MemberID   INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    FirstName  VARCHAR(60) NOT NULL,
    LastName   VARCHAR(60) NOT NULL,
    Email      VARCHAR(254) NOT NULL UNIQUE,
    Phone      VARCHAR(25),
    Department VARCHAR(100),
    JoinDate   DATE NOT NULL,
    Status     ENUM('Active', 'Inactive') NOT NULL DEFAULT 'Active'
) ENGINE=InnoDB;

-- 4. Librarian
CREATE TABLE Librarian (
    LibrarianID INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    FirstName   VARCHAR(60) NOT NULL,
    LastName    VARCHAR(60) NOT NULL,
    Email       VARCHAR(254) NOT NULL UNIQUE,
    Phone       VARCHAR(25),
    Role        VARCHAR(60) NOT NULL,
    Status      ENUM('Active', 'Inactive') NOT NULL DEFAULT 'Active'
) ENGINE=InnoDB;

-- 5. Author
CREATE TABLE Author (
    AuthorID  INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    FirstName VARCHAR(80) NOT NULL,
    LastName  VARCHAR(80) NOT NULL,
    Biography TEXT
) ENGINE=InnoDB;

-- 6. Book
CREATE TABLE Book (
    BookID          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    Title           VARCHAR(250) NOT NULL,
    ISBN            VARCHAR(20) NOT NULL UNIQUE,
    Edition         VARCHAR(30),
    PublicationYear SMALLINT UNSIGNED,
    CategoryID      INT UNSIGNED NOT NULL,
    PublisherID     INT UNSIGNED NOT NULL,
    CONSTRAINT fk_book_category FOREIGN KEY (CategoryID)
        REFERENCES Category (CategoryID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_book_publisher FOREIGN KEY (PublisherID)
        REFERENCES Publisher (PublisherID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_book_year CHECK (PublicationYear IS NULL OR PublicationYear BETWEEN 1000 AND 2100)
) ENGINE=InnoDB;

-- 7. BookCopy
CREATE TABLE BookCopy (
    CopyID        INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    BookID        INT UNSIGNED NOT NULL,
    AccessionNo   VARCHAR(40) NOT NULL UNIQUE,
    ShelfLocation VARCHAR(60) NOT NULL,
    Status        ENUM('Available', 'Issued', 'Reserved', 'Lost') NOT NULL DEFAULT 'Available',
    CONSTRAINT fk_copy_book FOREIGN KEY (BookID)
        REFERENCES Book (BookID) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 8. BookAuthor (Associative Entity resolving Book <-> Author M:N)
CREATE TABLE BookAuthor (
    BookAuthorID INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    BookID       INT UNSIGNED NOT NULL,
    AuthorID     INT UNSIGNED NOT NULL,
    CONSTRAINT uq_book_author UNIQUE (BookID, AuthorID),
    CONSTRAINT fk_bookauthor_book FOREIGN KEY (BookID)
        REFERENCES Book (BookID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_bookauthor_author FOREIGN KEY (AuthorID)
        REFERENCES Author (AuthorID) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 9. Loan
CREATE TABLE Loan (
    LoanID      INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    MemberID    INT UNSIGNED NOT NULL,
    CopyID      INT UNSIGNED NOT NULL,
    LibrarianID INT UNSIGNED NOT NULL,
    IssueDate   DATE NOT NULL,
    DueDate     DATE NOT NULL,
    ReturnDate  DATE NULL,
    Status      ENUM('Issued', 'Returned', 'Overdue') NOT NULL DEFAULT 'Issued',
    CONSTRAINT fk_loan_member FOREIGN KEY (MemberID)
        REFERENCES Member (MemberID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_loan_copy FOREIGN KEY (CopyID)
        REFERENCES BookCopy (CopyID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_loan_librarian FOREIGN KEY (LibrarianID)
        REFERENCES Librarian (LibrarianID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_loan_dates CHECK (DueDate >= IssueDate),
    CONSTRAINT chk_return_date CHECK (ReturnDate IS NULL OR ReturnDate >= IssueDate)
) ENGINE=InnoDB;

-- 10. Reservation
CREATE TABLE Reservation (
    ReservationID INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    MemberID      INT UNSIGNED NOT NULL,
    BookID        INT UNSIGNED NOT NULL,
    RequestDate   DATE NOT NULL,
    Status        ENUM('Pending', 'Fulfilled', 'Cancelled') NOT NULL DEFAULT 'Pending',
    CONSTRAINT fk_res_member FOREIGN KEY (MemberID)
        REFERENCES Member (MemberID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_res_book FOREIGN KEY (BookID)
        REFERENCES Book (BookID) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 11. Fine
CREATE TABLE Fine (
    FineID   INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    LoanID   INT UNSIGNED NOT NULL UNIQUE,
    Amount   DECIMAL(10, 2) NOT NULL,
    PaidDate DATE NULL,
    Status   ENUM('Unpaid', 'Paid', 'Waived') NOT NULL DEFAULT 'Unpaid',
    CONSTRAINT fk_fine_loan FOREIGN KEY (LoanID)
        REFERENCES Loan (LoanID) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_fine_amount CHECK (Amount >= 0)
) ENGINE=InnoDB;

-- Operational Audit Table for Phase 4 Trigger 2
CREATE TABLE BookCopy_Audit (
    AuditID   INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    CopyID    INT UNSIGNED NOT NULL,
    OldStatus VARCHAR(20) NOT NULL,
    NewStatus VARCHAR(20) NOT NULL,
    ChangedAt DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_copy_audit_copy FOREIGN KEY (CopyID)
        REFERENCES BookCopy (CopyID) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ============================================================================
-- PART 2: SAMPLE DATA INSERTION (FOREIGN-KEY-SAFE ORDER)
-- ============================================================================

INSERT INTO Category (CategoryName, Description) VALUES
('Computer Science', 'Algorithms, databases, operating systems, and software engineering'),
('Mathematics', 'Discrete mathematics, linear algebra, probability, and calculus'),
('Electronics', 'Digital logic, microprocessors, and embedded systems');

INSERT INTO Publisher (PublisherName, Email, Phone, AddressLine, City, State, PostalCode) VALUES
('Pearson Education', 'support@pearson.com', '+91-120-4306500', 'Sector 62', 'Noida', 'Uttar Pradesh', '201309'),
('McGraw Hill Education', 'india.support@mheducation.com', '+91-124-4383400', 'DLF Cyber City', 'Gurugram', 'Haryana', '122002'),
('PHI Learning', 'phi@phindia.com', '+91-11-43031100', 'Rimjhim House, Patparganj', 'New Delhi', 'Delhi', '110092');

INSERT INTO Member (FirstName, LastName, Email, Phone, Department, JoinDate, Status) VALUES
('Karandeep', 'Singh', 'karandeep.2510993822@chitkara.edu.in', '9876543210', 'CSE', '2025-08-01', 'Active'),
('Aarav', 'Sharma', 'aarav.sharma@chitkara.edu.in', '9876543211', 'CSE-AI', '2025-08-05', 'Active'),
('Simran', 'Kaur', 'simran.kaur@chitkara.edu.in', '9876543212', 'ECE', '2025-08-10', 'Active'),
('Rohan', 'Verma', 'rohan.verma@chitkara.edu.in', '9876543213', 'IT', '2025-08-12', 'Inactive');

INSERT INTO Librarian (FirstName, LastName, Email, Phone, Role, Status) VALUES
('Meenakshi', 'Gupta', 'meenakshi.lib@chitkara.edu.in', '9811122233', 'Head Librarian', 'Active'),
('Rajesh', 'Kumar', 'rajesh.lib@chitkara.edu.in', '9811122234', 'Circulation Assistant', 'Active');

INSERT INTO Author (FirstName, LastName, Biography) VALUES
('Ramez', 'Elmasri', 'Professor of Computer Science specializing in database systems.'),
('Shamkant', 'Navathe', 'Professor at Georgia Tech and co-author of Fundamentals of Database Systems.'),
('Abraham', 'Silberschatz', 'Professor at Yale University known for database and OS textbooks.'),
('Kenneth', 'Rosen', 'Mathematician and author of Discrete Mathematics and Its Applications.');

INSERT INTO Book (Title, ISBN, Edition, PublicationYear, CategoryID, PublisherID) VALUES
('Fundamentals of Database Systems', '9780133970777', '7th', 2016, 1, 1),
('Database System Concepts', '9780078022159', '7th', 2019, 1, 2),
('Discrete Mathematics and Its Applications', '9781259676512', '8th', 2018, 2, 2);

INSERT INTO BookAuthor (BookID, AuthorID) VALUES
(1, 1),
(1, 2),
(2, 3),
(3, 4);

INSERT INTO BookCopy (BookID, AccessionNo, ShelfLocation, Status) VALUES
(1, 'ACC-CS-101', 'Rack A1 - Shelf 2', 'Available'),
(1, 'ACC-CS-102', 'Rack A1 - Shelf 2', 'Available'),
(2, 'ACC-CS-103', 'Rack A1 - Shelf 3', 'Available'),
(3, 'ACC-MA-201', 'Rack B2 - Shelf 1', 'Available');

-- Seed one completed historical loan and one overdue loan for testing reports & fines
INSERT INTO Loan (MemberID, CopyID, LibrarianID, IssueDate, DueDate, ReturnDate, Status) VALUES
(1, 2, 1, DATE_SUB(CURDATE(), INTERVAL 30 DAY), DATE_SUB(CURDATE(), INTERVAL 16 DAY), DATE_SUB(CURDATE(), INTERVAL 18 DAY), 'Returned'),
(2, 3, 2, DATE_SUB(CURDATE(), INTERVAL 20 DAY), DATE_SUB(CURDATE(), INTERVAL 6 DAY), NULL, 'Overdue');

UPDATE BookCopy SET Status = 'Issued' WHERE CopyID = 3;

INSERT INTO Reservation (MemberID, BookID, RequestDate, Status) VALUES
(3, 2, CURDATE(), 'Pending');

INSERT INTO Fine (LoanID, Amount, PaidDate, Status) VALUES
(2, 15.00, NULL, 'Unpaid');

-- ============================================================================
-- PART 3: PHASE 4 - USER-DEFINED FUNCTIONS (2)
-- ============================================================================

DROP FUNCTION IF EXISTS fn_overdue_days;
DROP FUNCTION IF EXISTS fn_calculate_fine;

DELIMITER $$

-- Function 1: Calculate Overdue Days
CREATE FUNCTION fn_overdue_days(
    p_due_date   DATE,
    p_as_of_date DATE
)
RETURNS INT
DETERMINISTIC
NO SQL
BEGIN
    IF p_due_date IS NULL OR p_as_of_date IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Dates cannot be NULL';
    END IF;

    IF p_as_of_date <= p_due_date THEN
        RETURN 0;
    END IF;

    RETURN DATEDIFF(p_as_of_date, p_due_date);
END$$

-- Function 2: Calculate Fine Amount
CREATE FUNCTION fn_calculate_fine(
    p_overdue_days INT,
    p_daily_rate   DECIMAL(10, 2)
)
RETURNS DECIMAL(10, 2)
DETERMINISTIC
NO SQL
BEGIN
    IF p_overdue_days IS NULL OR p_overdue_days < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Overdue days cannot be negative or NULL';
    END IF;

    IF p_daily_rate IS NULL OR p_daily_rate < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Daily rate cannot be negative or NULL';
    END IF;

    RETURN ROUND(p_overdue_days * p_daily_rate, 2);
END$$

DELIMITER ;

-- ============================================================================
-- PART 4: PHASE 4 - TRIGGERS (2)
-- ============================================================================

DROP TRIGGER IF EXISTS trg_validate_library_loan;
DROP TRIGGER IF EXISTS trg_audit_bookcopy_status;

DELIMITER $$

-- Trigger 1: Validate a Loan Before Inserting
CREATE TRIGGER trg_validate_library_loan
BEFORE INSERT ON Loan
FOR EACH ROW
BEGIN
    DECLARE v_copy_count   INT DEFAULT 0;
    DECLARE v_copy_status  VARCHAR(20);
    DECLARE v_active_count INT DEFAULT 0;

    SELECT COUNT(*), MAX(Status)
      INTO v_copy_count, v_copy_status
      FROM BookCopy
     WHERE CopyID = NEW.CopyID;

    IF v_copy_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Book copy does not exist';
    END IF;

    IF v_copy_status <> 'Available' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Book copy is not available';
    END IF;

    SELECT COUNT(*)
      INTO v_active_count
      FROM Loan
     WHERE CopyID = NEW.CopyID
       AND ReturnDate IS NULL
       AND Status IN ('Issued', 'Overdue');

    IF v_active_count > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'This copy already has an active loan';
    END IF;

    IF NEW.DueDate < NEW.IssueDate THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Due date cannot be before issue date';
    END IF;
END$$

-- Trigger 2: Audit BookCopy Status Updates
CREATE TRIGGER trg_audit_bookcopy_status
AFTER UPDATE ON BookCopy
FOR EACH ROW
BEGIN
    IF NOT (OLD.Status <=> NEW.Status) THEN
        INSERT INTO BookCopy_Audit (CopyID, OldStatus, NewStatus)
        VALUES (OLD.CopyID, OLD.Status, NEW.Status);
    END IF;
END$$

DELIMITER ;

-- ============================================================================
-- PART 5: PHASE 4 - STORED PROCEDURES (2)
-- ============================================================================

DROP PROCEDURE IF EXISTS sp_issue_book_copy;
DROP PROCEDURE IF EXISTS sp_member_loan_summary;

DELIMITER $$

-- Procedure 1: Issue a Book Copy Safely
CREATE PROCEDURE sp_issue_book_copy(
    IN  p_member_id    INT UNSIGNED,
    IN  p_copy_id      INT UNSIGNED,
    IN  p_librarian_id INT UNSIGNED,
    IN  p_due_date     DATE,
    OUT p_loan_id      INT UNSIGNED,
    OUT p_message      VARCHAR(200)
)
BEGIN
    DECLARE v_member_count    INT DEFAULT 0;
    DECLARE v_librarian_count INT DEFAULT 0;
    DECLARE v_copy_count      INT DEFAULT 0;
    DECLARE v_copy_status     VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_loan_id = NULL;
        SET p_message = 'Loan creation failed; transaction rolled back';
        RESIGNAL;
    END;

    SET p_loan_id = NULL;
    SET p_message = '';

    IF p_due_date IS NULL OR p_due_date < CURDATE() THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Due date must be today or later';
    END IF;

    START TRANSACTION;

    SELECT COUNT(*) INTO v_member_count
      FROM Member
     WHERE MemberID = p_member_id;

    IF v_member_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Member does not exist';
    END IF;

    SELECT COUNT(*) INTO v_librarian_count
      FROM Librarian
     WHERE LibrarianID = p_librarian_id;

    IF v_librarian_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Librarian does not exist';
    END IF;

    SELECT COUNT(*), MAX(Status)
      INTO v_copy_count, v_copy_status
      FROM BookCopy
     WHERE CopyID = p_copy_id
       FOR UPDATE;

    IF v_copy_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Book copy does not exist';
    END IF;

    IF v_copy_status <> 'Available' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Book copy is not available';
    END IF;

    INSERT INTO Loan (MemberID, CopyID, LibrarianID, IssueDate, DueDate, Status)
    VALUES (p_member_id, p_copy_id, p_librarian_id, CURDATE(), p_due_date, 'Issued');

    SET p_loan_id = LAST_INSERT_ID();

    UPDATE BookCopy
       SET Status = 'Issued'
     WHERE CopyID = p_copy_id;

    COMMIT;
    SET p_message = 'Book copy issued successfully';
END$$

-- Procedure 2: Get Member Loan Summary
CREATE PROCEDURE sp_member_loan_summary(
    IN  p_member_id   INT UNSIGNED,
    OUT p_loan_count  INT,
    OUT p_unpaid_fine DECIMAL(12, 2)
)
BEGIN
    DECLARE v_exists INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET p_loan_count = 0;
        SET p_unpaid_fine = 0.00;
        RESIGNAL;
    END;

    SELECT COUNT(*) INTO v_exists
      FROM Member
     WHERE MemberID = p_member_id;

    IF v_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Member does not exist';
    END IF;

    SELECT COUNT(DISTINCT l.LoanID),
           IFNULL(SUM(CASE WHEN f.Status = 'Unpaid' THEN f.Amount ELSE 0 END), 0)
      INTO p_loan_count, p_unpaid_fine
      FROM Loan l
      LEFT JOIN Fine f ON f.LoanID = l.LoanID
     WHERE l.MemberID = p_member_id;
END$$

DELIMITER ;

-- ============================================================================
-- PART 6: PHASE 4 - CURSOR PROGRAMS (2)
-- ============================================================================

DROP PROCEDURE IF EXISTS sp_cursor_overdue_loans;
DROP PROCEDURE IF EXISTS sp_cursor_member_loan_summary;

DELIMITER $$

-- Cursor Program 1: Overdue Loan Report
CREATE PROCEDURE sp_cursor_overdue_loans()
BEGIN
    DECLARE v_done        INT DEFAULT 0;
    DECLARE v_loan_id     INT UNSIGNED;
    DECLARE v_member_id   INT UNSIGNED;
    DECLARE v_member_name VARCHAR(130);
    DECLARE v_copy_id     INT UNSIGNED;
    DECLARE v_due_date    DATE;

    DECLARE cur_overdue CURSOR FOR
        SELECT l.LoanID,
               l.MemberID,
               CONCAT(m.FirstName, ' ', m.LastName),
               l.CopyID,
               l.DueDate
          FROM Loan l
          JOIN Member m ON m.MemberID = l.MemberID
         WHERE l.ReturnDate IS NULL
           AND l.DueDate < CURDATE()
           AND l.Status IN ('Issued', 'Overdue')
         ORDER BY l.DueDate, l.LoanID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_overdue_loans;
    CREATE TEMPORARY TABLE tmp_overdue_loans (
        LoanID     INT UNSIGNED,
        MemberID   INT UNSIGNED,
        MemberName VARCHAR(130),
        CopyID     INT UNSIGNED,
        DueDate    DATE
    );

    OPEN cur_overdue;
    read_loop: LOOP
        FETCH cur_overdue INTO v_loan_id, v_member_id, v_member_name, v_copy_id, v_due_date;
        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;
        INSERT INTO tmp_overdue_loans
        VALUES (v_loan_id, v_member_id, v_member_name, v_copy_id, v_due_date);
    END LOOP;
    CLOSE cur_overdue;

    SELECT * FROM tmp_overdue_loans ORDER BY DueDate, LoanID;
END$$

-- Cursor Program 2: Member Borrowing Summary
CREATE PROCEDURE sp_cursor_member_loan_summary()
BEGIN
    DECLARE v_done         INT DEFAULT 0;
    DECLARE v_member_id    INT UNSIGNED;
    DECLARE v_member_name  VARCHAR(130);
    DECLARE v_total_loans  INT;
    DECLARE v_active_loans INT;

    DECLARE cur_member CURSOR FOR
        SELECT m.MemberID,
               CONCAT(m.FirstName, ' ', m.LastName),
               COUNT(l.LoanID),
               SUM(CASE WHEN l.ReturnDate IS NULL AND l.Status IN ('Issued', 'Overdue') THEN 1 ELSE 0 END)
          FROM Member m
          LEFT JOIN Loan l ON l.MemberID = m.MemberID
         GROUP BY m.MemberID, m.FirstName, m.LastName
         ORDER BY m.MemberID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_member_loan_summary;
    CREATE TEMPORARY TABLE tmp_member_loan_summary (
        MemberID    INT UNSIGNED,
        MemberName  VARCHAR(130),
        TotalLoans  INT,
        ActiveLoans INT
    );

    OPEN cur_member;
    read_loop: LOOP
        FETCH cur_member INTO v_member_id, v_member_name, v_total_loans, v_active_loans;
        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;
        INSERT INTO tmp_member_loan_summary
        VALUES (v_member_id, v_member_name, v_total_loans, IFNULL(v_active_loans, 0));
    END LOOP;
    CLOSE cur_member;

    SELECT * FROM tmp_member_loan_summary ORDER BY MemberID;
END$$

DELIMITER ;

-- ============================================================================
-- PART 7: VERIFICATION & DEMO QUERIES (SAFE TO RUN END-TO-END)
-- ============================================================================

-- 1. Test User-Defined Functions
SELECT fn_overdue_days('2026-12-01', '2026-12-09') AS Overdue_Days;
SELECT fn_calculate_fine(8, 2.50) AS Fine_Amount;

-- 2. Test Safe Book Issue Stored Procedure (issues CopyID 1 to MemberID 1)
SET @new_loan = NULL;
SET @msg = '';
CALL sp_issue_book_copy(1, 1, 1, DATE_ADD(CURDATE(), INTERVAL 14 DAY), @new_loan, @msg);
SELECT @new_loan AS New_Loan_ID, @msg AS Result;

-- 3. Test Member Loan Summary Stored Procedure (checks MemberID 2 with unpaid fine)
SET @loan_count = 0;
SET @unpaid_total = 0.00;
CALL sp_member_loan_summary(2, @loan_count, @unpaid_total);
SELECT @loan_count AS Loan_Count, @unpaid_total AS Unpaid_Fine_Total;

-- 4. Test Cursor Reports
CALL sp_cursor_overdue_loans();
CALL sp_cursor_member_loan_summary();

-- 5. Verify Audit Trigger Log
SELECT * FROM BookCopy_Audit ORDER BY AuditID DESC;

-- 6. Verify Created Database Objects
SHOW TABLES;
SHOW PROCEDURE STATUS WHERE Db = DATABASE();
SHOW FUNCTION STATUS WHERE Db = DATABASE();
SHOW TRIGGERS;
