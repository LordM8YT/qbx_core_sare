-- Tables of qb-phone (its .sql file is for MySQL). `date` is milliseconds since 1970.
CREATE TABLE IF NOT EXISTS player_contacts (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  citizenid VARCHAR(50) NOT NULL,
  name VARCHAR(50) NOT NULL,
  number VARCHAR(50) NOT NULL,
  iban VARCHAR(50) NOT NULL DEFAULT '0'
);
CREATE INDEX IF NOT EXISTS player_contacts_citizenid ON player_contacts (citizenid);

CREATE TABLE IF NOT EXISTS phone_invoices (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  citizenid VARCHAR(50) NOT NULL,
  amount INTEGER NOT NULL,
  society VARCHAR(50) NOT NULL,
  sender VARCHAR(50) NOT NULL,
  sendercitizenid VARCHAR(50) NOT NULL,
  candecline INTEGER NOT NULL DEFAULT 1,
  reason VARCHAR(256)
);
CREATE INDEX IF NOT EXISTS phone_invoices_citizenid ON phone_invoices (citizenid);

CREATE TABLE IF NOT EXISTS phone_messages (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  citizenid VARCHAR(50) NOT NULL,
  number VARCHAR(50) NOT NULL,
  messages TEXT NOT NULL,
  UNIQUE (citizenid, number)
);

CREATE TABLE IF NOT EXISTS player_mails (
  mailid INTEGER PRIMARY KEY AUTOINCREMENT,
  citizenid VARCHAR(50) NOT NULL,
  sender VARCHAR(50) NOT NULL,
  subject VARCHAR(100) NOT NULL,
  message TEXT NOT NULL,
  date INTEGER NOT NULL,
  button TEXT
);
CREATE INDEX IF NOT EXISTS player_mails_citizenid ON player_mails (citizenid);

CREATE TABLE IF NOT EXISTS phone_tweets (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  citizenid VARCHAR(50) NOT NULL,
  firstName VARCHAR(50) NOT NULL,
  lastName VARCHAR(50) NOT NULL,
  message TEXT NOT NULL,
  date INTEGER NOT NULL
);
