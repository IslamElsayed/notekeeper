# Builds the props for the React components. Permissions are decided here
# (from NoteUser roles), so the components only show the URLs they are given.
module NotesHelper
  def notes_index_props(note_users)
    {
      notes: note_users.map do |note_user|
        note = note_user.note
        {
          id: note.id,
          title: note.title,
          body: note.body,
          url: note_path(note),
          edit_url: (edit_note_path(note) if note_user.can_edit?),
          destroy_url: (note_path(note) if note_user.can_manage?)
        }
      end
    }
  end

  def note_props(note, note_users:, current_note_user:, invitable_users:)
    can_manage = current_note_user&.can_manage?

    {
      note: {
        title: note.title,
        body: note.body,
        tags: note.tags.map { |tag| { id: tag.id, name: tag.name, notes_count: tag.notes_count } }
      },
      collaborators: note_users.map do |note_user|
        {
          id: note_user.id,
          email: note_user.user.email,
          role: note_user.role,
          remove_url: (note_note_user_path(note, note_user) if can_manage && !note_user.creator?)
        }
      end,
      invite: (if can_manage && invitable_users.any?
        {
          url: note_note_users_path(note),
          users: invitable_users.map { |user| { id: user.id, email: user.email } },
          roles: NoteUser::SHAREABLE_ROLES
        }
      end)
    }
  end

  def note_form_props(note)
    {
      action: note.persisted? ? note_path(note) : notes_path,
      method: note.persisted? ? "patch" : "post",
      submit_label: note.persisted? ? "Update Note" : "Create Note",
      note: {
        title: note.title,
        body: note.body,
        tags: note.tags.map { |tag| { id: tag.id, name: tag.name } }
      },
      errors: note.errors.full_messages,
      suggestions: Tag.order(:name).map { |tag| { id: tag.id, name: tag.name } },
      tags_url: tags_path
    }
  end
end
