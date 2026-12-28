class Tag < ApplicationRecord
  has_many :note_tags, dependent: :destroy
  has_many :notes, through: :note_tags

  normalizes :name, with: ->(name) { name.strip }

  validates :name, presence: true, uniqueness: true
end
