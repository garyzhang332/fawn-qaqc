DELIMITER $$
CREATE PROCEDURE `wx_step_mean_std_loop_dist`()
BEGIN
		-- declare all needed parameters in here
		DECLARE dist_done INTEGER DEFAULT 0;
		DECLARE dist INTEGER DEFAULT 1;
		-- DECLARE loc INTEGER DEFAULT 110;
		-- DECLARE ruleid  INTEGER DEFAULT 0;
			
		DECLARE dist_cur
			cursor FOR
				Select distinct district
				from testfawn.station
                where district not in (0);
				

				
		DECLARE CONTINUE HANDLER FOR NOT FOUND SET dist_done = 1;
		
		drop table if exists wx_latest_step_mean_std;
		create table wx_latest_step_mean_std
		(Loc_ID INT,
		M_ID INT,
		mean DECIMAL(10,6),
		std DECIMAL(10,6)
		);
		
		drop table if exists debug;
		create table debug
		(Loc_ID INT,
		M_ID INT);
		
		
		
		OPEN dist_cur;
			-- select 'checkpoint';
			loopDist: LOOP
				FETCH dist_cur INTO dist;
				IF dist_done = 1 THEN  
					LEAVE loopDist;
				END IF;
			   
				call wx_step_mean_std_loop_MID(dist);
				
			END LOOP loopDist;
		CLOSE dist_cur;
END$$
DELIMITER ;
