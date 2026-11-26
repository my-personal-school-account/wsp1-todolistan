require 'sqlite3'
require_relative '../config'

puts "Använder databasen: #{DB_PATH}"

puts "🧹 Tar bort de gamla tabellerna..."
File.delete(DB_PATH) if File.exist?(DB_PATH)
db = SQLite3::Database.new(DB_PATH)

puts "🧱 Skapar tabeller..."
db.execute('CREATE TABLE tags (id INTEGER PRIMARY KEY AUTOINCREMENT)')
db.execute('CREATE TABLE tag_fields (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  info_type TEXT NOT NULL,
  tag_id INTEGER NOT NULL,
  required INTEGER NOT NULL,
  description TEXT NOT NULL)')
db.execute('CREATE TABLE tag_info (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  tag_field_info INTEGER NOT NULL,
  todo_id INTEGER NOT NULL,
  info BLOB NOT NULL)')

puts "🍎 Fyller på med data..."
db.execute('INSERT INTO todos (name, description, completed) VALUES ("Köp mjölk", "3 lite mellanmjölk, eko", 1)')
db.execute('INSERT INTO todos (name, description, completed) VALUES ("Köp julgran", "En rödgran", 0)')
db.execute('INSERT INTO todos (name, description, completed) VALUES ("Pynta gran", "Glöm inte lamporna i granen och tomten", 0)')

puts "✅ Databasen är seedad!"
