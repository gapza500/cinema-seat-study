WITH reg AS (
 SELECT count(*) total,sum(d.entry_kind='branded_auditorium' and d.status='seed') seed_brand,sum(d.status='seed') seed,sum(d.status='added') added,
 sum(d.entry_kind='venue_label') venue,sum(d.entry_kind='branded_auditorium') branded
 FROM cinema c LEFT JOIN cinema_directory d ON d.theater_id=c.cinemaID
), file_totals AS (
 SELECT count(*) files,sum(source_rows) records,sum(blank_rows) blank,
 sum(label_rows) labeled,sum(nonlabel_rows) other,sum(uncovered_labels) missed
 FROM cinema_directory_coverage WHERE source_kind='seat'
), checks AS (
 SELECT count(*) tests,sum(actual=baseline AND signed_delta=0 AND alert_over_1pct=0) ok FROM collector_metric
)
SELECT * FROM reg CROSS JOIN file_totals CROSS JOIN checks;