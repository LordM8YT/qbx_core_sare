-- qbx_core.sql for SARE's built-in SQLite database. SARE runs this file once,
-- when the resource starts for the first time.
CREATE TABLE users (
  userId INTEGER PRIMARY KEY AUTOINCREMENT,
  username TEXT,
  license TEXT,
  license2 TEXT,
  fivem TEXT,
  discord TEXT
);
CREATE INDEX idx_users_license ON users (license);
CREATE INDEX idx_users_license2 ON users (license2);
CREATE INDEX idx_users_fivem ON users (fivem);
CREATE INDEX idx_users_discord ON users (discord);

CREATE TABLE players (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  userId INTEGER,
  citizenid TEXT NOT NULL UNIQUE COLLATE NOCASE,
  cid INTEGER,
  license TEXT NOT NULL,
  name TEXT NOT NULL,
  money TEXT NOT NULL,
  charinfo TEXT,
  job TEXT NOT NULL,
  gang TEXT,
  position TEXT NOT NULL,
  metadata TEXT NOT NULL,
  inventory TEXT,
  phone_number TEXT,
  last_updated TEXT NOT NULL DEFAULT (datetime('now', 'localtime')),
  last_logged_out TEXT
);
CREATE INDEX idx_players_license ON players (license);
CREATE INDEX idx_players_last_updated ON players (last_updated);

-- MySQL's ON UPDATE current_timestamp()
CREATE TRIGGER players_last_updated AFTER UPDATE ON players
WHEN NEW.last_updated IS OLD.last_updated
BEGIN
  UPDATE players SET last_updated = datetime('now', 'localtime') WHERE id = NEW.id;
END;

CREATE TABLE bans (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT,
  license TEXT,
  discord TEXT,
  ip TEXT,
  reason TEXT,
  expire INTEGER,
  bannedby TEXT NOT NULL DEFAULT 'LeBanhammer'
);
CREATE INDEX idx_bans_license ON bans (license);
CREATE INDEX idx_bans_discord ON bans (discord);
CREATE INDEX idx_bans_ip ON bans (ip);

CREATE TABLE player_groups (
  citizenid TEXT NOT NULL COLLATE NOCASE REFERENCES players (citizenid) ON UPDATE CASCADE ON DELETE CASCADE,
  "group" TEXT NOT NULL,
  type TEXT NOT NULL,
  grade INTEGER NOT NULL,
  PRIMARY KEY (citizenid, type, "group")
);
