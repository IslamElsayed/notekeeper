# Access to a note follows the current user's NoteUser role on it:
# any role can read, updaters and above can edit, owners and the creator
# can delete the note and manage who it is shared with.
class NotePolicy < ApplicationPolicy
  def show? = note_user.present?
  def update? = note_user&.can_edit? || false
  def destroy? = note_user&.can_manage? || false
  def share? = destroy?

  private
    def note_user
      return @note_user if defined?(@note_user)

      @note_user = record.note_user_for(user)
    end
end
