import { csrfToken } from "./csrf"

// A one-button form for non-GET actions (delete, revoke), asking first.
export default function ButtonForm({ action, method = "post", label, confirm = "Are you sure?" }) {
  const handleSubmit = (event) => {
    if (confirm && !window.confirm(confirm)) event.preventDefault()
  }

  return (
    <form action={action} method="post" className="inline" onSubmit={handleSubmit}>
      <input type="hidden" name="_method" value={method} />
      <input type="hidden" name="authenticity_token" value={csrfToken()} />
      <button type="submit">{label}</button>
    </form>
  )
}
