class User < ApplicationRecord
  has_secure_password

  has_many :sessions, dependent: :destroy
  has_many :gameplays, dependent: :destroy
  has_many :matches, through: :gameplays
  has_many :moves, dependent: :destroy

  validates :email, presence: true, uniqueness: { case_sensitive: false }, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :username, presence: true, uniqueness: { case_sensitive: false }, length: { minimum: 2, maximum: 20 }
  validates :password, length: { minimum: 8 }, allow_nil: true

  normalizes :email, with: ->(e) { e.strip.downcase }
  normalizes :username, with: ->(u) { u.strip }

  def to_param
    username
  end
end
