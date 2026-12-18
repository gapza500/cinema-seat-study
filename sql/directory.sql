SELECT status, entry_kind, COUNT(*) AS n
FROM cinema_directory
WHERE theater_id IS NOT NULL
GROUP BY status, entry_kind
ORDER BY status DESC, entry_kind DESC;
