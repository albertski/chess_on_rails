class Gameplay < ApplicationRecord
  belongs_to :user
  belongs_to :match

  enum :side, { white: 0, black: 1 }, default: :white

  validates :user, :match, :side, presence: true
  validates :side, uniqueness: { scope: :match_id }
end
