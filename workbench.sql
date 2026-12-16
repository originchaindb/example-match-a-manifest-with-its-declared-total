-- Match a manifest with its declared total
-- Run each statement separately in a fresh development database.

CREATE TABLE unishop.manifest (id TEXT PRIMARY KEY, container TEXT, listed BIGINT, actual BIGINT);

INSERT INTO unishop.manifest VALUES ('A', 'Red', 5, 4), ('B', 'Red', 3, 4), ('C', 'Blue', 2, 2);

SELECT container, SUM(listed) AS planned, SUM(actual) AS found
FROM unishop.manifest
GROUP BY container
ORDER BY container;

SELECT id, actual - listed AS drift
FROM unishop.manifest
WHERE actual <> listed
ORDER BY id;
