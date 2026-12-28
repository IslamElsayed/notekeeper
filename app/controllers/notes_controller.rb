class NotesController < ApplicationController
  before_action :set_note, only: %i[show edit update destroy]

  def index
    @note_users = current_user.note_users.includes(:note)
  end

  def show
    @note_users = @note.note_users.includes(:user)
    @current_note_user = @note_users.find { |note_user| note_user.user_id == current_user.id }
    @invitable_users = User.where.not(id: @note.user_ids).order(:email)
  end

  def new
    @note = Note.new
  end

  def edit
  end

  def create
    @note = Note.new(note_params.merge(creator: current_user))

    if @note.save
      redirect_to @note, notice: "Note was successfully created."
    else
      render :new, status: :unprocessable_content
    end
  end

  def update
    if @note.update(note_params)
      redirect_to @note, notice: "Note was successfully updated."
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @note.destroy!
    redirect_to notes_path, notice: "Note was successfully destroyed.", status: :see_other
  end

  private
    def set_note
      @note = Note.find(params[:id])
      authorize @note
    end

    def note_params
      params.expect(note: [ :title, :body, tag_ids: [] ])
    end
end
