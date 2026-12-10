require 'sqlite3'
require_relative '../config'

puts "Använder databasen: #{DB_PATH}"

puts '🧹 Tar bort de gamla tabellerna...'
File.delete(DB_PATH) if File.exist?(DB_PATH)
db = SQLite3::Database.new(DB_PATH)

puts '🧱 Skapar tabeller...'
db.execute('CREATE TABLE todos (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  description TEXT)')
db.execute('CREATE TABLE tags (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  description TEXT)')
db.execute('CREATE TABLE todo_tag_rel (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  todo_id INTEGER NOT NULL,
  tag_id INTEGER NOT NULL)')
# db.execute('CREATE TABLE tag_tag_rel (
#   id INTEGER PRIMARY KEY AUTOINCREMENT,
#   tag_parent_id INTEGER NOT NULL,
#   tag_child_id INTEGER NOT NULL)')

puts '🍎 Fyller på med data...'
db.execute('INSERT INTO todos (name, description) VALUES ("Köp mjölk", "3 liter mellanmjölk, eko")')
db.execute('INSERT INTO todos (name, description) VALUES ("Gör läxa", "Matteläxa")')
db.execute('INSERT INTO todos (name, description) VALUES ("Köp dator", "laptop")')

db.execute('INSERT INTO tags (name) VALUES ("Avklarad")')
db.execute('INSERT INTO tags (name) VALUES ("Högprioriterad")')

db.execute('INSERT INTO todo_tag_rel (todo_id, tag_id) VALUES (1, 1)')
db.execute('INSERT INTO todo_tag_rel (todo_id, tag_id) VALUES (1, 2)')

puts '✅ Databasen är seedad!'
