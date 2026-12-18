-- A raw label is not a physical venue. Count known labels once per exact spelling.
WITH by_name AS (
 SELECT l.raw_label, count(DISTINCT l.source_tag) n_files,
 sum(l.occurrences) n, sum(CASE WHEN d.theater_id IS NULL THEN l.occurrences ELSE 0 END) pending
 FROM th_directory_source s JOIN th_directory_label l USING(source_tag)
 JOIN cinema_directory d USING(canonical_key) WHERE s.source_kind='seat' GROUP BY l.raw_label
)
SELECT raw_label,n_files,n,pending FROM by_name ORDER BY pending DESC,n DESC,raw_label;