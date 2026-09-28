-- seed.sql - generated shipments for the bench. No people: references, depots, states.
CREATE TABLE shipments (id INT PRIMARY KEY, ref CHAR(9) NOT NULL, depot VARCHAR(12) NOT NULL,
  status VARCHAR(12) NOT NULL, updated DATETIME NOT NULL);
INSERT INTO shipments SELECT seq, CONCAT('KF-', LPAD(seq, 6, '0')),
  ELT(1 + seq % 4, 'Leeds', 'Bristol', 'Derby', 'Hull'),
  ELT(1 + seq % 3, 'booked', 'in-transit', 'delivered'),
  '2026-09-01 00:00:00' + INTERVAL seq MINUTE FROM seq_1_to_1200;
