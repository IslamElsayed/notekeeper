import { useState } from "react"

// Type a tag name and press Enter (or comma) to add it. Existing tags are
// offered as suggestions through a <datalist>.
export default function TagInput({ tags, suggestions, onAdd, onRemove }) {
  const [text, setText] = useState("")

  const add = () => {
    const name = text.trim()
    if (name === "") return
    onAdd(name)
    setText("")
  }

  const handleKeyDown = (event) => {
    if (event.key === "Enter" || event.key === ",") {
      event.preventDefault()
      add()
    }
  }

  return (
    <div className="tag-input">
      <ul className="tag-list">
        {tags.map((tag) => (
          <li key={tag.id} className="tag">
            {tag.name}
            <button type="button" title={`Remove tag ${tag.name}`} aria-label={`Remove tag ${tag.name}`} onClick={() => onRemove(tag)}>×</button>
          </li>
        ))}
      </ul>
      <input
        id="note_tags"
        list="tag-suggestions"
        placeholder="Add a tag"
        value={text}
        onChange={(event) => setText(event.target.value)}
        onKeyDown={handleKeyDown}
      />
      <button type="button" onClick={add}>Add tag</button>
      <datalist id="tag-suggestions">
        {suggestions.map((tag) => <option key={tag.id} value={tag.name} />)}
      </datalist>
    </div>
  )
}
