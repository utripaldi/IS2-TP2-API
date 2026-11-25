class MetricaContenido
  attr_reader :likes, :dislikes
  attr_accessor :codigo

  def initialize(codigo = nil, likes: 0, dislikes: 0)
    @codigo = codigo
    @likes = likes.to_i
    @dislikes = dislikes.to_i
  end
end
