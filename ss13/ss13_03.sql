delimiter //
CREATE TRIGGER trg_before_insert_likes
BEFORE INSERT ON likes
FOR EACH ROW
BEGIN

DECLARE post_owner_id INT;

    SELECT user_id 
    INTO post_owner_id
    FROM posts
    WHERE post_id = NEW.post_id;

    IF NEW.user_id = post_owner_id THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Khong duoc like bai viet cua chinh minh';
    END IF;


end //
delimiter ;



delimiter // 
create trigger tg_update_like
after update
on likes for each row
begin
  IF OLD.post_id <> NEW.post_id THEN

        UPDATE posts
        SET like_count = like_count - 1
        WHERE post_id = OLD.post_id;

        UPDATE posts
        SET like_count = like_count + 1
        WHERE post_id = NEW.post_id;
        end if;
end //
delimiter ;