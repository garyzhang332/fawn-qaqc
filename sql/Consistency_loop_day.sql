DELIMITER $$
CREATE PROCEDURE `Consistency_loop_day`(IN last_time date, IN LocID nchar(4))
BEGIN
-- DECLARE done INTEGER DEFAULT 0;
DECLARE days date;
DECLARE done INTEGER DEFAULT 0;
DECLARE day_wx_latest date;


DECLARE date_cur 
	Cursor for 
    select distinct date(Time_UTC) From testfawn.wx_latest where date(Time_UTC) > last_time and Loc_ID = LocID
    order by date(Time_UTC) asc;

DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

SET day_wx_latest = date_format((SELECT date(MAX(Time_UTC)) from testfawn.wx_latest where loc_id = LocID), '%Y-%m-%d');

Open date_cur;   
	getdays: LOOP
		FETCH date_cur into days; 
        IF done = 1 THEN
			LEAVE getdays;
		END IF;
        
		IF days > day_wx_latest THEN
			call Everyday_consistency_check(days, LocID); 
		END IF;
        
--         select days;

    END LOOP getdays;
close date_cur;
END$$
DELIMITER ;
