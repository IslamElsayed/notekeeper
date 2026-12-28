# Moves tags from the habtm notes_tags table to a NoteTag join model, so
# tags.notes_count can be a real counter cache. The old after_add/after_remove
# callbacks missed notes being destroyed, so counts are recomputed here.
class ReplaceNotesTagsWithNoteTags < ActiveRecord::Migration[8.1]
  def up
    create_table :note_tags do |t|
      t.references :note, null: false, foreign_key: true
      t.references :tag, null: false, foreign_key: true
      t.timestamps
    end
    add_index :note_tags, %i[note_id tag_id], unique: true

    execute <<~SQL
      INSERT INTO note_tags (note_id, tag_id, created_at, updated_at)
      SELECT DISTINCT notes_tags.note_id, notes_tags.tag_id, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
      FROM notes_tags
      INNER JOIN notes ON notes.id = notes_tags.note_id
      INNER JOIN tags ON tags.id = notes_tags.tag_id
    SQL
    drop_table :notes_tags

    execute "UPDATE tags SET notes_count = (SELECT COUNT(*) FROM note_tags WHERE note_tags.tag_id = tags.id)"
    change_column_default :tags, :notes_count, from: nil, to: 0
    change_column_null :tags, :notes_count, false, 0
  end

  def down
    change_column_null :tags, :notes_count, true
    change_column_default :tags, :notes_count, from: 0, to: nil

    create_join_table :tags, :notes do |t|
      t.index %i[tag_id note_id]
      t.index %i[note_id tag_id]
    end
    execute "INSERT INTO notes_tags (note_id, tag_id) SELECT note_id, tag_id FROM note_tags"
    drop_table :note_tags
  end
end
