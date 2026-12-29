-- What a job or gang owns together: sare/society.lua.
CREATE TABLE IF NOT EXISTS society_accounts (
  name VARCHAR(50) PRIMARY KEY,
  money INTEGER NOT NULL DEFAULT 0
);
