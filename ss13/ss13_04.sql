CREATE TABLE post_history (
    history_id INT PRIMARY KEY AUTO_INCREMENT,
    post_id INT,
    old_content TEXT,
    new_content TEXT,
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    changed_by_user_id INT,
    
    FOREIGN KEY (post_id) REFERENCES posts(post_id)
        ON DELETE CASCADE
);

DELIMITER $$

CREATE TRIGGER trg_before_update_posts
BEFORE UPDATE ON posts
FOR EACH ROW
BEGIN

    IF OLD.content <> NEW.content THEN
        
        INSERT INTO post_history(
            post_id,
            old_content,
            new_content,
            changed_at,
            changed_by_user_id
        )
        VALUES (
            OLD.post_id,
            OLD.content,
            NEW.content,
            NOW(),
            OLD.user_id
        );
        
    END IF;
END $$

DELIMITER ;


CREATE TABLE post_delete_log (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    post_id INT,
    deleted_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    deleted_by_user_id INT
);

DELIMITER $$

CREATE TRIGGER trg_after_delete_posts
AFTER DELETE ON posts
FOR EACH ROW
BEGIN
    INSERT INTO post_delete_log(post_id, deleted_by_user_id)
    VALUES (OLD.post_id, OLD.user_id);
END $$

DELIMITER ;

