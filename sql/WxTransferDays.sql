DELIMITER $$
CREATE PROCEDURE `WxTransferDays`(IN last_time date, IN LocID nchar(4))
BEGIN
-- DECLARE done INTEGER DEFAULT 0;
DECLARE days date;
DECLARE done INTEGER DEFAULT 0;

DECLARE date_cur 
	Cursor for 
    select distinct date(UTC) From testfawn.wx where date(UTC) > last_time and ID = LocID
    order by date(UTC) asc;

DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

Open date_cur;   
	getdays: LOOP
		FETCH date_cur into days; 
        IF done = 1 THEN
			LEAVE getdays;
		END IF;
        select days;
		call WxTransferM(days, LocID); 
    END LOOP getdays;
close date_cur;
END$$
DELIMITER ;
