class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :trackable, :validatable

  has_many :note_users, dependent: :destroy
  has_many :notes, through: :note_users

  # Notes this user created go with them; access to other notes is removed.
  before_destroy :destroy_created_notes, prepend: true

  private
    def destroy_created_notes
      Note.where(id: note_users.creator.select(:note_id)).destroy_all
    end
end
