CREATE TABLE friendships (
    follower_id INT,
    followee_id INT,
    status ENUM('pending', 'accepted') DEFAULT 'accepted',
    
    PRIMARY KEY (follower_id, followee_id),
    
    FOREIGN KEY (follower_id) REFERENCES users(user_id)
        ON DELETE CASCADE,
        
    FOREIGN KEY (followee_id) REFERENCES users(user_id)
        ON DELETE CASCADE
);

DELIMITER $$

CREATE TRIGGER trg_after_insert_friendship
AFTER INSERT ON friendships
FOR EACH ROW
BEGIN
    -- Chi tang follower_count neu trang thai accepted
    IF NEW.status = 'accepted' THEN
        UPDATE users
        SET follower_count = follower_count + 1
        WHERE user_id = NEW.followee_id;
    END IF;
END $$

DELIMITER ;


DELIMITER $$

CREATE TRIGGER trg_after_delete_friendship
AFTER DELETE ON friendships
FOR EACH ROW
BEGIN
    -- Chi giam follower_count neu quan he da accepted
    IF OLD.status = 'accepted' THEN
        UPDATE users
        SET follower_count = follower_count - 1
        WHERE user_id = OLD.followee_id;
    END IF;
END $$

DELIMITER ;


DELIMITER $$

CREATE PROCEDURE follow_user(
    IN p_follower_id INT,
    IN p_followee_id INT,
    IN p_status ENUM('pending','accepted')
)
BEGIN
    -- Chan tu follow chinh minh
    IF p_follower_id = p_followee_id THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Khong the follow chinh minh';
    END IF;

    -- Kiem tra da ton tai quan he chua
    IF EXISTS (
        SELECT 1 FROM friendships
        WHERE follower_id = p_follower_id
          AND followee_id = p_followee_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Quan he follow da ton tai';
    END IF;

    -- Neu hop le thi them moi
    INSERT INTO friendships(follower_id, followee_id, status)
    VALUES(p_follower_id, p_followee_id, p_status);
END $$

DELIMITER ;



DELIMITER $$

CREATE PROCEDURE follow_user(
    IN p_follower_id INT,
    IN p_followee_id INT,
    IN p_status ENUM('pending','accepted')
)
BEGIN

    IF p_follower_id = p_followee_id THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Khong the follow chinh minh';
    END IF;

    IF EXISTS (
        SELECT 1 FROM friendships
        WHERE follower_id = p_follower_id
          AND followee_id = p_followee_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Quan he follow da ton tai';
    END IF;

    INSERT INTO friendships(follower_id, followee_id, status)
    VALUES(p_follower_id, p_followee_id, p_status);
END $$

DELIMITER ;


CREATE VIEW user_profile AS
SELECT 
    
    u.username,
    u.follower_count,
    u.post_count,
    sum(p.like_count) total_likes,
    p.content  recent_posts
FROM users u
LEFT JOIN posts p ON u.user_id = p.user_id
GROUP BY  u.username

;
SELECT * FROM user_profile
ORDER BY username ASC, created_at DESC;



