import ButtonForm from "./ButtonForm"

export default function NotesIndex({ notes }) {
  return (
    <table>
      <thead>
        <tr>
          <th>Title</th>
          <th>Body</th>
          <th colSpan="3"></th>
        </tr>
      </thead>
      <tbody>
        {notes.map((note) => (
          <tr key={note.id}>
            <td>{note.title}</td>
            <td>{note.body}</td>
            <td><a href={note.url}>Show</a></td>
            <td>{note.edit_url && <a href={note.edit_url}>Edit</a>}</td>
            <td>{note.destroy_url && <ButtonForm action={note.destroy_url} method="delete" label="Destroy" />}</td>
          </tr>
        ))}
      </tbody>
    </table>
  )
}
