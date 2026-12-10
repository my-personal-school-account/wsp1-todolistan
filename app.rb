require 'debug'
require 'awesome_print'

class App < Sinatra::Base
  register Sinatra::Reloader

  def db
    return @db if @db

    @db = SQLite3::Database.new(DB_PATH)
    @db.results_as_hash = true

    @db
  end

  get '/' do
    redirect('/todos')
  end

  get '/todos' do
    @todos = db.execute('SELECT * FROM todos')
    erb(:'todos/index')
  end

  get '/tags' do
    @tags = db.execute('SELECT * FROM tags')
    erb(:'tags/index')
  end

  get '/todos/new' do
    @tags = db.execute('SELECT * FROM tags')
    erb(:"todos/new")
  end

  get '/tags/new' do
    erb(:"tags/new")
  end

  get '/todos/:id' do |id|
    @todo = db.execute('SELECT * FROM todos WHERE id=?', id).first
    @tags = db.execute('SELECT *
      FROM ((todo_tag_rel
        INNER JOIN todos ON todo_tag_rel.todo_id = todos.id)
        INNER JOIN tags ON todo_tag_rel.tag_id = tags.id)
      WHERE todo_id = ?', id)

    erb(:'todos/show')
  end

  get '/todos/:id/edit' do |id|
    @todo = db.execute('SELECT * FROM todos WHERE id=?', id).first
    @tags = db.execute('SELECT * FROM tags')

    @selected_tags = db.execute('SELECT tags.id
      FROM ((todo_tag_rel
        INNER JOIN todos ON todo_tag_rel.todo_id = todos.id)
        INNER JOIN tags ON todo_tag_rel.tag_id = tags.id)
      WHERE todo_id = ?', id).map { |hash| hash['id'] }
    erb(:"todos/edit")
  end

  get '/tags/:id' do |id|
    @tag = db.execute('SELECT * FROM tags WHERE id=?', id).first
    @todos = db.execute('SELECT *
      FROM ((todo_tag_rel
        INNER JOIN tags ON todo_tag_rel.tag_id = tags.id)
        INNER JOIN todos ON todo_tag_rel.todo_id = todos.id)
      WHERE tag_id = ?', id)

    erb(:'tags/show')
  end

  get '/tags/:id/edit' do |id|
    @tag = db.execute('SELECT * FROM tags WHERE id=?', id).first

    erb(:"tags/edit")
  end

  post '/todos/new' do
    db.execute(
      'INSERT INTO todos (name, description) VALUES (?, ?)',
      [params['tname'], params['desc']]
    )
    todo_id = db.last_insert_row_id
    tag_ids = params['tag_ids']
    tag_ids&.each do |tag_id|
      db.execute(
        'INSERT INTO todo_tag_rel (todo_id, tag_id) VALUES (?, ?)',
        [todo_id, tag_id]
      )
    end
    redirect('/todos')
  end

  post '/tags/new' do
    db.execute(
      'INSERT INTO tags (name, description) VALUES (?, ?)',
      [params['tname'], params['desc']]
    )
    redirect('/tags')
  end

  post '/todos/:id/edit' do |id|
    db.execute('UPDATE todos
      SET name=?, description=?
      WHERE id=?',
               [params['tname'], params['desc'], id])

    params['add_tag_ids']&.each do |tag_id|
      db.execute(
        'INSERT INTO todo_tag_rel (todo_id, tag_id) VALUES (?, ?)',
        [id, tag_id]
      )
    end

    params['delete_tag_ids']&.each do |tag_id|
      db.execute(
        'DELETE FROM todo_tag_rel WHERE todo_id = ? AND tag_id = ?',
        [id, tag_id]
      )
    end
    redirect('/todos')
  end

  post '/tags/:id/edit' do |id|
    db.execute('UPDATE tags
      SET name=?, description=?
      WHERE id=?',
               [params['tname'], params['desc'], id])
    redirect('/tags')
  end

  post '/todos/:id/delete' do |id|
    db.execute('DELETE FROM todos WHERE id = ?', id)
    db.execute('DELETE FROM todo_tag_rel WHERE todo_id = ?', id)
    redirect('/todos')
  end

  post '/tags/:id/delete' do |id|
    db.execute('DELETE FROM tags WHERE id = ?', id)
    db.execute('DELETE FROM todo_tag_rel WHERE tag_id = ?', id)
    redirect('/tags')
  end
end
