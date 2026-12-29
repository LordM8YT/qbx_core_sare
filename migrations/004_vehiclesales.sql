-- Table of qbx_vehiclesales (its .sql file is for MySQL).
CREATE TABLE IF NOT EXISTS occasion_vehicles (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  seller VARCHAR(50),
  price INTEGER,
  description TEXT,
  plate VARCHAR(50),
  model VARCHAR(50),
  mods TEXT,
  occasionid VARCHAR(50),
  vehicleId INTEGER UNIQUE REFERENCES player_vehicles (id) ON DELETE CASCADE ON UPDATE CASCADE
);
