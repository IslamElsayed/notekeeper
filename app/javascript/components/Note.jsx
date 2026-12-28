import { csrfToken } from "./csrf"
import ButtonForm from "./ButtonForm"

export default function Note({ note, collaborators, invite }) {
  return (
    <div>
      <p>
        <strong>Title:</strong>
        <br />
        {note.title}
      </p>

      <p>
        <strong>Body:</strong>
        <br />
        {note.body}
      </p>

      <div>
        <strong>Tags:</strong>
        {note.tags.map((tag) => (
          <p key={tag.id}>{`${tag.name} (${tag.notes_count} notes)`}</p>
        ))}
      </div>

      <table>
        <thead>
          <tr>
            <th>Email</th>
            <th>Role</th>
            <th></th>
          </tr>
        </thead>
        <tbody>
          {collaborators.map((collaborator) => (
            <tr key={collaborator.id}>
              <td>{collaborator.email}</td>
              <td>{collaborator.role}</td>
              <td>
                {collaborator.remove_url && (
                  <ButtonForm action={collaborator.remove_url} method="delete" label="Remove" />
                )}
              </td>
            </tr>
          ))}
        </tbody>
      </table>

      {invite && (
        <form action={invite.url} method="post">
          <input type="hidden" name="authenticity_token" value={csrfToken()} />
          <label htmlFor="note_user_user_id">User</label>
          <select name="note_user[user_id]" id="note_user_user_id">
            {invite.users.map((user) => (
              <option value={user.id} key={user.id}>{user.email}</option>
            ))}
          </select>
          <label htmlFor="note_user_role">Role</label>
          <select name="note_user[role]" id="note_user_role">
            {invite.roles.map((role) => (
              <option value={role} key={role}>{role}</option>
            ))}
          </select>
          <button type="submit">Invite</button>
        </form>
      )}
    </div>
  )
}
