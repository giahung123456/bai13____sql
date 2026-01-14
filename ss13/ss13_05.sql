DELIMITER $$

CREATE PROCEDURE add_user(
    IN p_username VARCHAR(50),
    IN p_email VARCHAR(100),
    IN p_created_at DATE
)
BEGIN
    INSERT INTO users(username, email, created_at)
    VALUES (p_username, p_email, p_created_at);
END $$

DELIMITER ;


DELIMITER $$

CREATE TRIGGER trg_before_insert_users
BEFORE INSERT ON users
FOR EACH ROW
BEGIN
    -- Kiem tra email co @ va .
    IF NEW.email NOT LIKE '%@%.%' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Email khong hop le';
    END IF;

    -- Kiem tra username chi gom chu, so va underscore
    IF NEW.username NOT REGEXP '^[A-Za-z0-9_]+$' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Username chua ky tu dac biet khong hop le';
    END IF;
END $$

DELIMITER ;


CALL add_user('david_01', 'david01@gmail.com', '2025-01-10');
