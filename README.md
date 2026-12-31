# FAWN QA/QC procedures

MySQL stored procedures for the quality assurance and quality control (QA/QC) of the Florida Automated Weather Network (FAWN, https://fawn.ifas.ufl.edu), and the tables with the bounds, limits and rules that they use. The procedures were written in 2019–2020 at the Department of Agricultural and Biological Engineering, University of Florida, together with FAWN.

The procedure is described in

> Zhang, C., S. Wu, Z. Yu, and W. Lusher: Design and application of multi-layer quality assurance and quality control for the Florida Automated Weather Network. Manuscript in preparation.

The files were copied from the FAWN test database (schema `testfawn`, MySQL 8.0) on 20 October 2026. The observations are not in this repository. FAWN data with quality flags can be downloaded from https://fawn.ifas.ufl.edu/data/fawn_data_qaqc_pub/.

## Tables in the database

- `wx` is the original FAWN table. It has one row for each station and 15-min record and one column for each variable. The procedures never change it.
- `wx_latest` holds the same data in long form, one row for each station, time and variable (`Loc_ID`, `district`, `Time_UTC`, `M_ID`, `sensor_reading`, `quality_flag`, `Update_Time`). The flags are written here.
- `station` gives the district of each station.
- The other tables are in `tables/` and are listed below.

## What runs each day

A scheduled event calls `WxTransferID` once a day. It copies the new days from `wx` to `wx_latest` (`WxTransferDays`, `WxTransferM`), and every value starts with flag 0. The five checks follow in the order of the table. Each check has three procedures: the first loops over the stations, the second over the days, and the third checks one station on one day.

| Check | Procedures | Flags |
|---|---|---|
| Missing values | `wx_missing_check`, `Missing_check_loop_day`, `Everyday_Missing_check` | 4 |
| Duplicates | `wx_duplicate_check`, `Duplicate_check_loop_day`, `Everyday_duplicate_check` | 5 |
| Range | `Range_check`, `Range_loop_day`, `Everyday_Range_check` | 1, 2, 3 |
| Time step | `Step_check`, `Step_loop_day`, `Everyday_step` | 7 |
| Consistency | `Consistency_check`, `Consistency_loop_day`, `Everyday_consistency_check` | 61 to 64 |

### Missing values

For each variable, the procedure lists the times of the day that are in `wx` but have no row in `wx_latest` for the station. If there are fewer than 16 of them (less than four hours), it adds a row with the value 9999 and flag 4 at each of these times for which the station has a record. Longer gaps get no rows.

### Duplicates

If the same station, time and variable occur more than once in `wx_latest`, every copy gets flag 5. Nothing is deleted.

### Range

Each value is compared with three ranges from `fawn_ranges`: the range of the station's district (`Dynamic`), the Florida range and the global range. A value inside the district range keeps flag 0. A value outside the district range but inside the Florida range gets flag 1. Outside the Florida range but inside the global range it gets flag 2, and outside the global range it gets flag 3. Rain and wind (`M_ID` 8, 9 and 11 to 17) and the placeholder 9999 are skipped.

### Time step

For each variable, the procedure takes the readings at 0000, 0400, 0800, 1200, 1600 and 2000 and the change between two readings four hours apart. The limits are the mean ± 3 standard deviations of these changes for the station and variable, from `wx_latest_step_mean_std`. If a change is outside the limits, all values of the variable in those four hours get flag 7, unless they already have another flag. Rain and wind are skipped.

`wx_step_mean_std_loop_dist` rebuilds `wx_latest_step_mean_std` from the data in `wx_latest`. It calls `wx_step_mean_std_loop_MID` and `wx_step_mean_std_loop_loc`.

### Consistency

Each row of `consisitency_rules` has a condition written in SQL, the variable to flag and the flag. For every time of the day, the procedure reads the values of all variables at the station and tests each condition. If a condition holds, its flag is written to that variable, unless the value already has a flag from 1 to 5. A rule can be added or changed in the table without changing the procedure.

## Files in `tables/`

- `fawn_ranges.csv`: lower and upper bounds of each variable. `range_type` is `Global`, `Florida` or `Dynamic`. The `Dynamic` rows are the district ranges, and `D_ID` is the district.
- `wx_latest_step_mean_std.csv`: mean and standard deviation of the four-hour changes for each station and variable.
- `consisitency_rules.csv`: the consistency rules.
- `wx_measurement.csv` and `fawn_measurement.csv`: the variables with their `M_ID`, column name in `wx`, unit and description.
- `fawn_regions.csv`: the districts.
- `fawn_qc_flags.csv`: meaning of the flags.

## Notes on this copy

The calls to the five checks are at the end of `WxTransferID`. They are commented out in the test database, so the scheduled event there only copies the data.

In `Everyday_Range_check`, the cursor over the variables is limited to `M_ID = 1`.

The `DEFINER` clause was removed from each `CREATE PROCEDURE` statement. Nothing else was changed.

## License

The code and the tables are released under the MIT License (see `LICENSE`).
