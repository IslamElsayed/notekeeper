import { createElement } from "react"
import { createRoot } from "react-dom/client"
import Note from "./components/Note"
import NoteForm from "./components/NoteForm"
import NotesIndex from "./components/NotesIndex"

const components = { Note, NoteForm, NotesIndex }

// Views render <div data-react-component="Name" data-props="{...}"> through
// ApplicationHelper#react_component. Module scripts run after the document
// is parsed, so the placeholders are already in the DOM.
document.querySelectorAll("[data-react-component]").forEach((element) => {
  const component = components[element.dataset.reactComponent]
  const props = JSON.parse(element.dataset.props)
  createRoot(element).render(createElement(component, props))
})
