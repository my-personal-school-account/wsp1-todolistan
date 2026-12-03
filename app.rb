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
    @todos = db.execute('SELECT * FROM todos')
    @tags = db.execute('SELECT * FROM tags')
    # @thing = db.execute('SELECT todos.id todos.name, GROUP_CONCAT(tags.name) AS tags
    #   FROM todos
    #   LEFT JOIN todo_tags_rel ON todo_tags_rel.todo_id = todos.id
    #   LEFT JOIN tags          ON tags.id = todo_tags_rel.tag_id')
    erb(:'todos/index')
  end

  get '/todos/new' do
    @tags = db.execute('SELECT * FROM tags')
    erb(:"todos/new")
  end

  get '/todos/:id' do |id|
    @todo = db.execute('SELECT * FROM todos WHERE id=?', id).first
    @tags = db.execute('SELECT *
      FROM ((todo_tag_rel
        INNER JOIN todos ON todo_tag_rel.todo_id = todos.id)
        INNER JOIN tags ON todo_tag_rel.tag_id = tags.id)
      WHERE todo_id = ?', id)

    ap @tags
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
    ap @selected_tags
    erb(:"todos/edit")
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
    redirect('/')
  end
end
