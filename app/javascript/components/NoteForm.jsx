import { useState } from "react"
import { csrfToken } from "./csrf"
import TagInput from "./TagInput"

export default function NoteForm({ action, method, submit_label, note, errors, suggestions, tags_url }) {
  const [tags, setTags] = useState(note.tags)
  const [tagError, setTagError] = useState(null)

  const addTag = async (name) => {
    setTagError(null)
    if (tags.some((tag) => tag.name === name)) return

    const tag = suggestions.find((suggestion) => suggestion.name === name) ?? (await createTag(name))
    if (tag) setTags((current) => (current.some(({ id }) => id === tag.id) ? current : [...current, tag]))
  }

  const createTag = async (name) => {
    const response = await fetch(tags_url, {
      method: "POST",
      headers: { "Content-Type": "application/json", Accept: "application/json", "X-CSRF-Token": csrfToken() },
      body: JSON.stringify({ tag: { name } })
    })
    const body = await response.json()
    if (response.ok) return body

    setTagError(body.errors?.join(", ") ?? "Could not add the tag")
    return null
  }

  const removeTag = (removed) => setTags((current) => current.filter((tag) => tag.id !== removed.id))

  return (
    <form action={action} acceptCharset="UTF-8" method="post">
      <input type="hidden" name="_method" value={method} />
      <input type="hidden" name="authenticity_token" value={csrfToken()} />

      {errors.length > 0 && (
        <div id="error_explanation">
          <h2>{errors.length} error(s) prohibited this note from being saved:</h2>
          <ul>
            {errors.map((message) => <li key={message}>{message}</li>)}
          </ul>
        </div>
      )}

      <div className="field">
        <label htmlFor="note_title">Title</label>
        <input type="text" name="note[title]" id="note_title" defaultValue={note.title} />
      </div>

      <div className="field">
        <label htmlFor="note_body">Body</label>
        <textarea name="note[body]" id="note_body" defaultValue={note.body}></textarea>
      </div>

      <div className="field">
        <label htmlFor="note_tags">Tags</label>
        <TagInput tags={tags} suggestions={suggestions} onAdd={addTag} onRemove={removeTag} />
        {tagError && <p className="alert">{tagError}</p>}
        {/* The blank value lets an update clear every tag. */}
        <input type="hidden" name="note[tag_ids][]" value="" />
        {tags.map((tag) => <input type="hidden" name="note[tag_ids][]" value={tag.id} key={tag.id} />)}
      </div>

      <div className="actions">
        <input type="submit" value={submit_label} />
      </div>
    </form>
  )
}
