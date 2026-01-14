
drop table likes;
CREATE TABLE likes (
    like_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    post_id INT,
    liked_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(user_id)
        ON DELETE CASCADE,
        
    FOREIGN KEY (post_id) REFERENCES posts(post_id)
        ON DELETE CASCADE
);

drop trigger if exists tg_insert_like;


delimiter // 
create trigger tg_insert_like
after insert
on likes for each row
begin
update posts set like_count=like_count+1 where post_id= new.post_id;
end //


INSERT INTO likes (user_id, post_id, liked_at) VALUES

(2, 1, '2025-01-10 11:00:00'),

(3, 1, '2025-01-10 13:00:00'),

(1, 3, '2025-01-11 10:00:00'),

(3, 4, '2025-01-12 16:00:00');



drop trigger if exists tg_delete_like;
delimiter // 
create trigger tg_delete_like
after delete
on likes for each row
begin
update posts set like_count=like_count-1 where post_id= old.post_id;
end //

INSERT INTO likes (user_id, post_id, liked_at) VALUES (2, 4, NOW());

DELETE FROM likes;

SHOW TRIGGERS LIKE 'likes';

