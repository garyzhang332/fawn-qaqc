DELIMITER $$
CREATE PROCEDURE `Everyday_step`(IN days DATE, IN loc INT)
BEGIN

	DECLARE MID integer DEFAULT 0;
	DECLARE MID_done int default 0;
	DECLARE cur_MID
    -- cursor for all the M_ID
	cursor FOR
		Select M_ID
		from testfawn.wx_measurement 
        where M_ID <> 8 and M_ID <> 9 and M_ID <> 11 and M_ID <> 12 and M_ID <> 13 and M_ID <> 14 and M_ID <> 15 and M_ID <> 16 and M_ID <> 17;
        
	DECLARE CONTINUE HANDLER FOR NOT FOUND SET MID_done = 1;
	
	-- loop all the M_ID
	open cur_MID;
		loopMID: loop
			fetch cur_MID into MID;
			if MID_done = 1 then  
				leave loopMID;
			end if;
            
      
            drop table if exists t1;
			drop table if exists t2;
            drop table if exists result;
			-- select data in day to be checked, process it with 4-h interval
            -- qulity_flag <> 4 means take all the data except those with "missing" flags 
			Create temporary table t1
			select Loc_ID, M_ID, Time_UTC, sensor_reading
			from wx_latest
			where quality_flag <> 4 and M_ID = MID and Loc_ID = loc and date(Time_UTC) = DATE_FORMAT(days, '%Y-%m-%d') and MINUTE(Time_UTC) = 0 and HOUR(Time_UTC) % 4 = 0;
			
	
			-- initialize user variable for catching lagged value
			SET @prev_time=NULL;
			SET @prev_sensor=NULL;
			-- a simulated "lag" function is implemented for calculate time and sensor_reading differences
			create temporary table t2 
			select Loc_ID, M_ID, StartTime, EndTime, TIMESTAMPDIFF(HOUR, StartTime, EndTime) as TimeDiff, curr_sensor_reading - pre_sensor_reading as SensorDiff from   
			(select Loc_ID, M_ID, date_format(@prev_time,'%Y-%m-%d %H:%i:%S')as StartTime, @prev_time:=Time_UTC as EndTime, round(@prev_sensor,2) as pre_sensor_reading, @prev_sensor:=sensor_reading as curr_sensor_reading
			  from t1 order by Loc_ID, M_ID) temp1
			  where StartTime is not null and pre_sensor_reading is not null;
			
            -- exclude the data where time intervals are not 4h 
			create temporary table result
				select Loc_ID, M_ID, StartTime, EndTime, SensorDiff as step_change
				from t2
				where TimeDiff = 4;
			
			-- obtain bounds of difference range from mean and std stored in another table, being caculated based on data in wx_latest
			-- select @LowerBound:=(mean-3*std) , @UpperBound:=(mean+3*std)
			-- from testfawn.wx_latest_step_mean_std
			-- where M_ID = MID and Loc_ID = loc;
            
			select (mean-3*std) , (mean+3*std)
            into  @LowerBound, @UpperBound
			from testfawn.wx_latest_step_mean_std
			where M_ID = MID and Loc_ID = loc;
			
            -- inner block for updating quality flags based on caculated results
			Updates_block: BEGIN
				DECLARE time_done int default 0;
				DECLARE start_update datetime;
				DECLARE end_update datetime;
				DECLARE cur_updateTime
				-- cursor for start time and end time of the time intervals
				-- where step change is not in a reasonable range
				cursor for
					select StartTime, EndTime 
					from result
					where step_change not between @LowerBound and @UpperBound;
					
				DECLARE CONTINUE HANDLER FOR NOT FOUND SET time_done = 1;

				-- loop for all the suspicious time intervals	
				open cur_updateTime;
					updateFlags: loop
						fetch cur_updateTime into start_update, end_update;
						if time_done = 1 then  
							leave updateFlags;
						end if;
						update testfawn.wx_latest
							-- label quality flags of all the timepoints in suspicious time interval as "7"
							set quality_flag = 7,
								Update_Time = now()
							where M_ID = MID and Loc_ID = loc and date(Time_UTC) = DATE_FORMAT(days, '%Y-%m-%d') and Time_UTC between start_update and end_update and quality_flag not in (1,2,3,4,5,61,62,63,64);
					end loop updateFlags;
				close cur_updateTime;
                
			END Updates_block;
            
		end loop loopMID;
	close cur_MID;
END$$
DELIMITER ;
