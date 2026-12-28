# A user's access to a note. Every note has exactly one creator; other users
# are added through Note#share.
class NoteUser < ApplicationRecord
  SHAREABLE_ROLES = %w[reader updater owner].freeze
  EDITOR_ROLES = %w[updater owner creator].freeze
  MANAGER_ROLES = %w[owner creator].freeze

  belongs_to :user
  belongs_to :note

  enum :role, { reader: 0, updater: 1, owner: 2, creator: 3 }, validate: true

  validates :user_id, uniqueness: { scope: :note_id, message: "already has access to this note" }
  validates :role, inclusion: { in: SHAREABLE_ROLES, message: "%{value} cannot be shared" }, on: :share

  before_destroy :keep_creator, unless: :destroyed_by_association

  def can_edit? = role.in?(EDITOR_ROLES)
  def can_manage? = role.in?(MANAGER_ROLES)

  private
    def keep_creator
      return unless creator?

      errors.add(:base, "The note's creator cannot be removed")
      throw :abort
    end
end
