DELIMITER $$
CREATE PROCEDURE `Missing_check_loop_day`(IN last_time date, IN LocID nchar(4))
BEGIN
-- DECLARE done INTEGER DEFAULT 0;
DECLARE days date;
DECLARE done INTEGER DEFAULT 0;
DECLARE day_wx_latest date;


DECLARE date_cur 
	Cursor for 
    select distinct date(UTC) From testfawn.wx where date(UTC) >= last_time and ID = LocID 
    order by date(UTC) asc;

DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;

SET day_wx_latest = date_format((SELECT date(MAX(Time_UTC)) from testfawn.wx_latest where loc_id = LocID), '%Y-%m-%d');

Open date_cur;   
	getdays: LOOP
		FETCH date_cur into days; 
        IF done = 1 THEN
			LEAVE getdays;
		END IF;
		
		IF days > day_wx_latest THEN
			call Everyday_Missing_check(days, LocID); 
		END IF;

        
    END LOOP getdays;
close date_cur;
END$$
DELIMITER ;
