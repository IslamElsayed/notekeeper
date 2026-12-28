class Note < ApplicationRecord
  has_many :note_users, dependent: :destroy
  has_many :users, through: :note_users
  has_many :note_tags, dependent: :destroy
  has_many :tags, through: :note_tags

  # The user creating the note. Set it when building a new note; afterwards
  # it is read back from the note's "creator" NoteUser.
  attr_writer :creator

  validates :title, :body, presence: true
  validates :creator, presence: true, on: :create

  after_create :add_creator

  def creator
    @creator ||= note_users.creator.first&.user
  end

  def note_user_for(user)
    return if user.nil?

    note_users.find_by(user:)
  end

  # Gives +user+ access to the note with +role+. Returns the NoteUser, which
  # is not persisted if the role cannot be shared or the user already has access.
  def share(user, role)
    note_users.new(user:, role:).tap { |note_user| note_user.save(context: :share) }
  end

  private
    def add_creator
      note_users.create!(user: creator, role: :creator)
    end
end
