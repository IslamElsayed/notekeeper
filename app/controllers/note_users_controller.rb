# Shares a note with another user (create) or revokes their access (destroy).
class NoteUsersController < ApplicationController
  before_action :set_note

  def create
    user = User.find_by(id: note_user_params[:user_id])
    note_user = @note.share(user, note_user_params[:role])

    if note_user.persisted?
      redirect_to @note, notice: "Note was successfully shared."
    else
      redirect_to @note, alert: note_user.errors.full_messages.to_sentence
    end
  end

  def destroy
    note_user = @note.note_users.find(params[:id])

    if note_user.destroy
      redirect_to @note, notice: "Access was successfully revoked.", status: :see_other
    else
      redirect_to @note, alert: note_user.errors.full_messages.to_sentence, status: :see_other
    end
  end

  private
    def set_note
      @note = Note.find(params[:note_id])
      authorize @note, :share?
    end

    def note_user_params
      params.expect(note_user: %i[user_id role])
    end
end
