-- Run prepare.sql once first on the same v30 connection.
-- Pairs are label x venue x title x hall x type x displayed price, not tickets.
-- Most represented titles fixed at default n>0. Both periods use the same pair weights.
WITH top_titles AS (
 SELECT title, count(*) AS full_pairs FROM v_time_priced_pairs
 GROUP BY title ORDER BY full_pairs DESC, title LIMIT 4
), selected AS (
 SELECT * FROM v_time_priced_pairs WHERE n0>=:floor AND n1>=:floor
), comparison AS (
 SELECT title,count(*) AS pairs,sum(n0) n0,sum(u0) u0,sum(n1) n1,sum(u1) u1,
  100.0*sum(1.0*(n0+n1)*u0/n0)/sum(n0+n1) AS early,
  100.0*sum(1.0*(n0+n1)*u1/n1)/sum(n0+n1) AS late,
  sum(u0*n1<u1*n0) AS higher, sum(u0*n1=u1*n0) AS equal, sum(u0*n1>u1*n0) AS lower
 FROM selected GROUP BY title
)
SELECT a.*, c.pairs,n0,u0,n1,u1,early,late,late-early AS gap,higher,equal,lower,
 (SELECT count(*) FROM selected) AS universe, (SELECT count(*) FROM comparison) AS films
FROM top_titles a LEFT JOIN comparison c USING(title) ORDER BY full_pairs DESC, a.title;