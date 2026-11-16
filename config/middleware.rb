class LogMiddleware
  def initialize(app)
    @app = app
  end

  def call(env)
    req = Rack::Request.new(env)
    cid = req.env['HTTP_CID'] || req.env['HTTP_X_CORRELATION_ID']
    correlation_id = cid || "cid:#{UUID.new.generate}"
    Thread.current[:cid] = correlation_id
    SemanticLogger.tagged(correlation_id) do
      status, headers, body = @app.call(env)
      headers['cid'] = correlation_id
      [status, headers, body]
    end
  end
end
