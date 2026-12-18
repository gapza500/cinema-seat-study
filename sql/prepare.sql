-- Run once per new mode=ro Theater v30 connection. Do not modify main.
PRAGMA temp_store=MEMORY;
BEGIN;
CREATE TEMP TABLE fact(label text,venue text,title text,hall text,clock text,seat_type text,posted text,records integer NOT NULL,n integer NOT NULL,u integer NOT NULL,unknown integer NOT NULL,PRIMARY KEY(label,venue,title,hall,clock,seat_type,posted),CHECK(records=n+unknown and 0<=u and u<=n and unknown>=0)) WITHOUT ROWID;
INSERT INTO temp.fact
SELECT f.date_label,r.cinema,r.movie,r.hall,r.time_raw,r.seat_type,r.price_raw,count(*),sum(status IN ('false','true')),sum(status='false'),sum(status NOT IN ('false','true')) FROM main.collector_seat r JOIN main.collector_source f ON r.source_id=f.source_id WHERE f.kind='seat' AND f.duplicate_of IS NULL AND disposition='keep' AND trim(hall)<>'' AND trim(movie)<>'' AND trim(cinema)<>'' AND length(time_raw)=5 AND time_raw GLOB '[0-2][0-9]:[0-5][0-9]' AND time_raw<'24:00' GROUP BY 1,2,3,4,5,6,7;
CREATE TEMP VIEW price_cell AS SELECT label,venue,title,hall,clock,seat_type,posted,records,n,u FROM fact WHERE clock>='12:00' AND clock<'18:00';
CREATE TEMP VIEW v_price_cells AS SELECT *,CASE WHEN clock<'14:00' THEN '12' WHEN clock<'16:00' THEN '14' ELSE '16' END slot FROM price_cell;
CREATE TEMP VIEW v_time_priced_base AS SELECT label,venue,title,hall,seat_type,posted,case when clock<'14:00' then 0 else 1 end AS arm,sum(n) n,sum(u) u FROM v_price_cells  GROUP BY label,venue,title,hall,seat_type,posted,arm;
CREATE TEMP VIEW v_time_priced_pairs AS SELECT x.label,x.venue,x.title,x.hall,x.seat_type,x.posted,x.n n0,x.u u0,y.n n1,y.u u1 FROM v_time_priced_base x JOIN v_time_priced_base y USING(label,venue,title,hall,seat_type,posted) WHERE x.arm=0 AND y.arm=1 AND x.n>0 AND y.n>0;
COMMIT;
