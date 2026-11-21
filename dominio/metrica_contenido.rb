class MetricaContenido
  attr_reader :likes, :dislikes

  def initialize(likes:, dislikes:)
    @likes = likes
    @dislikes = dislikes
  end
end
