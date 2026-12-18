-- Run prepare.sql once first on the same v30 connection.
-- Theater v30 read-only. One anchor per provenance label, venue, title, hall, displayed time.
-- An alternate is an existence test, never a second contribution to anchor volume.
WITH g AS (
 SELECT label,venue,title,hall,clock,sum(n) n,sum(u) u,sum(unknown) missing,
        cast(substr(clock,1,2) as integer)*60+cast(substr(clock,4,2) as integer) minute
 FROM fact GROUP BY label,venue,title,hall,clock HAVING sum(n)>0
), cut(k) AS (VALUES(1),(25),(50),(100)),
candidate AS MATERIALIZED (
 SELECT a.label,a.venue,a.title,a.hall,a.clock,b.n AS other_n,b.minute-a.minute AS delay,
 EXISTS(SELECT 1 FROM fact x JOIN fact y
   ON x.label=y.label AND x.venue=y.venue AND x.title=y.title AND x.seat_type=y.seat_type AND x.posted=y.posted
   WHERE x.label=a.label AND x.venue=a.venue AND x.title=a.title AND x.hall=a.hall AND x.clock=a.clock
    AND y.hall=b.hall AND y.clock=b.clock AND x.n>0 AND y.n>0 AND trim(x.seat_type)<>'' AND trim(x.posted)<>'') common,
 NOT EXISTS(SELECT 1 FROM fact x WHERE x.label=a.label AND x.venue=a.venue AND x.title=a.title AND x.hall=a.hall AND x.clock=a.clock AND x.u>0 AND NOT EXISTS(
  SELECT 1 FROM fact y WHERE y.label=x.label AND y.venue=x.venue AND y.title=x.title AND y.hall=b.hall AND y.clock=b.clock AND y.seat_type=x.seat_type AND y.posted=x.posted AND y.n>0
 )) covered
 FROM g a JOIN g b USING (label,venue,title)
 WHERE a.clock>='12:00' AND a.clock<'18:00' AND a.u*100<=:pct*a.n AND a.missing=0 AND b.hall<>a.hall AND b.missing=0
), flags AS (
 SELECT k,g.*,
 max(case when other_n>0 then 1 else 0 end) alt,
 max(case when other_n>=k then 1 else 0 end) big,
 max(case when other_n>=k and common then 1 else 0 end) matched,
 min(case when other_n>=k and common then abs(delay) end) nearest,
 min(case when other_n>=k and common and delay>0 then delay end) later,
 min(case when other_n>=k and common and covered then delay end) any_min,
 min(case when other_n>=k and common and covered and delay>0 then delay end) covered_later
 FROM g JOIN cut ON n>=k AND g.clock>='12:00' AND g.clock<'18:00' LEFT JOIN candidate USING(label,venue,title,hall,clock)
 GROUP BY k,g.label,g.venue,g.title,g.hall,g.clock
)
SELECT k,count(*) groups_n,sum(n) known,sum(u) unavailable,sum(missing) missing,
 sum(u*100<=:pct*n AND missing=0) screen_n,sum(alt) alternate,sum(big) both_size,sum(matched) common_offer,
 count(case when nearest<=60 then 1 end) either_60,
 count(case when later<=60 then 1 end) later_60,
 count(case when later<=90 then 1 end) later_90,
 count(case when later<=120 then 1 end) later_120,
 count(case when later<=150 then 1 end) later_150,
 count(case when covered_later<=60 then 1 end) all_impacted,
 count(case when covered_later<=60 and u<=4 then 1 end) priority,
 sum(case when later<=60 then u end) flags_u,sum(case when later<=60 then n end) flags_n
FROM flags GROUP BY k ORDER BY k;
