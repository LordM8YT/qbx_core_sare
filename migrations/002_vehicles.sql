-- Tables of qbx_vehicles and qbx_vehicleshop (their .sql files are for MySQL).
CREATE TABLE IF NOT EXISTS player_vehicles (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  license VARCHAR(50),
  citizenid VARCHAR(50) REFERENCES players (citizenid) ON DELETE CASCADE ON UPDATE CASCADE,
  vehicle VARCHAR(50),
  hash VARCHAR(50),
  mods TEXT,
  plate VARCHAR(15) NOT NULL UNIQUE,
  fakeplate VARCHAR(50),
  garage VARCHAR(50),
  fuel INTEGER DEFAULT 100,
  engine REAL DEFAULT 1000,
  body REAL DEFAULT 1000,
  state INTEGER DEFAULT 1,
  depotprice INTEGER NOT NULL DEFAULT 0,
  drivingdistance INTEGER,
  status TEXT,
  coords TEXT
);
CREATE INDEX IF NOT EXISTS player_vehicles_citizenid ON player_vehicles (citizenid);
CREATE TABLE IF NOT EXISTS vehicle_financing (
  vehicleId INTEGER PRIMARY KEY REFERENCES player_vehicles (id) ON DELETE CASCADE ON UPDATE CASCADE,
  balance INTEGER,
  paymentamount INTEGER,
  paymentsleft INTEGER,
  financetime INTEGER
);
