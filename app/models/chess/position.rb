module Chess
  class Position
    FILES = %w[a b c d e f g h].freeze
    RANKS = %w[1 2 3 4 5 6 7 8].freeze

    attr_reader :file, :rank

    def initialize(coord)
      coord = coord.to_s
      raise ArgumentError, "Invalid coordinate: #{coord}" unless coord.match?(/\A[a-h][1-8]\z/)
      @file = coord[0]
      @rank = coord[1]
    end

    def self.all
      @all ||= FILES.flat_map { |f| RANKS.map { |r| new("#{f}#{r}") } }.freeze
    end

    def file_index = FILES.index(file)
    def rank_num   = rank.to_i

    def +(vector)
      new_file_i = file_index + vector[0]
      new_rank_i = rank_num - 1 + vector[1]
      return nil unless new_file_i.between?(0, 7) && new_rank_i.between?(0, 7)
      Position.new("#{FILES[new_file_i]}#{new_rank_i + 1}")
    end

    def -(other)
      [ file_index - other.file_index, rank_num - other.rank_num ]
    end

    def to_s  = "#{file}#{rank}"
    def to_sym = to_s.to_sym
    def inspect = to_s

    def ==(other)
      other.is_a?(Position) && file == other.file && rank == other.rank
    end

    def eql?(other) = self == other
    def hash = to_s.hash
  end
end
