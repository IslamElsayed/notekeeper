# Notekeeper

A small Rails app for keeping notes and sharing them with other users. Each
note has a title, a body and any number of tags. The user who creates a note
can share it with other users as a **reader**, **updater** or **owner**:

| Role    | Read | Edit | Delete the note, share it, remove access |
|---------|------|------|------------------------------------------|
| reader  | yes  |      |                                          |
| updater | yes  | yes  |                                          |
| owner   | yes  | yes  | yes                                      |
| creator | yes  | yes  | yes (and cannot be removed)              |

Pages are rendered by Rails. The note list, the note page and the note form
are React components mounted on those pages.

## Stack

- Ruby 3.4.13 (`.ruby-version`), Node 22 (`.node-version`), Yarn 1
- Rails 8.1 with SQLite, Propshaft and Puma
- Devise for sign-up and sign-in, Pundit for authorization
- React 19, bundled with esbuild through `jsbundling-rails`
- Minitest, with Capybara and headless Chrome for system tests

## Setup

```sh
bin/setup --skip-server
```

This installs gems and JavaScript packages and prepares the database. To add a
demo user (`user@example.com` / `password123`) and four tags, run:

```sh
bin/rails db:seed
```

## Running

```sh
bin/dev
```

This starts Puma on http://localhost:3000 and esbuild in watch mode
(`Procfile.dev`). Sign up, or sign in as the seeded user.

In production, set `SECRET_KEY_BASE`, plus `APP_HOST` (used in password reset
emails) and `MAILER_SENDER`. The repo ships no encrypted credentials file. The
SQLite database lives in `storage/`.

## Testing

```sh
yarn build              # system tests load the built bundle
bin/rails test          # models, policy, controllers
bin/rails test:system   # browser tests; needs Google Chrome installed
```

`bin/rails test:system` also runs `yarn build` first (through
`jsbundling-rails`). GitHub Actions runs both suites on every push to `master`
and on pull requests (`.github/workflows/ci.yml`).

## Structure

- `app/models`: `Note`, `Tag`, `User`, and two join models. `NoteUser` holds a
  user's role on a note and knows what each role may do (`can_edit?`,
  `can_manage?`). `NoteTag` keeps `tags.notes_count` up to date as a counter
  cache.
- `app/policies/note_policy.rb`: Pundit rules built on the `NoteUser` role.
- `app/controllers`: `NotesController` (CRUD), `NoteUsersController` (share a
  note, revoke access) and `TagsController` (JSON endpoint the note form uses
  to add a tag by name).
- `app/helpers/notes_helper.rb`: builds the props for each React component,
  including the URLs a user may act on, so permission checks stay on the
  server.
- `app/javascript`: `application.js` mounts any
  `<div data-react-component data-props>` that `ApplicationHelper#react_component`
  renders. The components are in `app/javascript/components`.
