require "test_helper"

class NotesControllerTest < ActionDispatch::IntegrationTest
  test "redirects to sign in when signed out" do
    get notes_url

    assert_redirected_to new_user_session_url
  end

  test "index lists the user's notes with the links their role allows" do
    sign_in users(:bob)

    get root_url

    assert_response :success
    assert_select "h1", "Notes"
    assert_select "a[href=?]", new_note_path, "New Note"

    notes = react_props("NotesIndex")["notes"].index_by { |note| note["title"] }
    assert_equal [ "Groceries", "Project plan" ], notes.keys.sort

    plan = notes["Project plan"]
    assert_equal note_path(notes(:plan)), plan["url"]
    assert_equal edit_note_path(notes(:plan)), plan["edit_url"]
    assert_nil plan["destroy_url"], "an updater cannot destroy the note"

    assert_equal note_path(notes(:groceries)), notes["Groceries"]["destroy_url"]
  end

  test "index hides edit links from readers" do
    sign_in users(:carol)

    get notes_url

    note = react_props("NotesIndex")["notes"].sole
    assert_nil note["edit_url"]
    assert_nil note["destroy_url"]
  end

  test "index is empty for a user without notes" do
    sign_in users(:dave)

    get notes_url

    assert_empty react_props("NotesIndex")["notes"]
  end

  test "show renders the note, its tags and collaborators for a member" do
    sign_in users(:carol)

    get note_url(notes(:plan))

    assert_response :success
    props = react_props("Note")
    assert_equal "Project plan", props.dig("note", "title")
    assert_equal [ { "id" => tags(:work).id, "name" => "work", "notes_count" => 1 } ], props.dig("note", "tags")
    assert_equal %w[alice@example.com bob@example.com carol@example.com erin@example.com],
                 props["collaborators"].map { |c| c["email"] }.sort
    assert props["collaborators"].all? { |c| c["remove_url"].nil? }, "a reader cannot remove anyone"
    assert_nil props["invite"]
    assert_select "a[href=?]", edit_note_path(notes(:plan)), false
  end

  test "show lets a manager invite users without access and remove anyone but the creator" do
    sign_in users(:erin)

    get note_url(notes(:plan))

    props = react_props("Note")
    removable = props["collaborators"].to_h { |c| [ c["email"], c["remove_url"] ] }
    assert_nil removable["alice@example.com"]
    assert_equal note_note_user_path(notes(:plan), note_users(:carol_plan)), removable["carol@example.com"]

    assert_equal note_note_users_path(notes(:plan)), props.dig("invite", "url")
    assert_equal [ "dave@example.com" ], props.dig("invite", "users").map { |u| u["email"] }
    assert_equal %w[reader updater owner], props.dig("invite", "roles")
    assert_select "a[href=?]", edit_note_path(notes(:plan))
  end

  test "show leaves out the invite form when everyone already has access" do
    notes(:plan).share(users(:dave), "reader")
    sign_in users(:alice)

    get note_url(notes(:plan))

    assert_nil react_props("Note")["invite"]
  end

  test "show refuses users without access" do
    sign_in users(:dave)

    get note_url(notes(:plan))

    assert_redirected_to root_url
    follow_redirect!
    assert_select ".alert", "You are not authorized to perform this action."
  end

  test "show returns 404 for a missing note" do
    sign_in users(:alice)

    get note_url(id: 0)

    assert_response :not_found
  end

  test "new renders the form" do
    sign_in users(:dave)

    get new_note_url

    assert_response :success
    props = react_props("NoteForm")
    assert_equal notes_path, props["action"]
    assert_equal "post", props["method"]
    assert_equal "Create Note", props["submit_label"]
    assert_equal %w[home work], props["suggestions"].map { |tag| tag["name"] }
    assert_equal tags_path, props["tags_url"]
  end

  test "create makes the current user the creator" do
    sign_in users(:dave)

    assert_difference -> { Note.count } => 1, -> { NoteUser.count } => 1 do
      post notes_url, params: { note: { title: "Ideas", body: "Lots", tag_ids: [ "", tags(:home).id ] } }
    end

    note = Note.last
    assert_redirected_to note_url(note)
    assert_equal users(:dave), note.creator
    assert_equal [ tags(:home) ], note.tags
    follow_redirect!
    assert_select ".notice", "Note was successfully created."
  end

  test "create re-renders the form with errors" do
    sign_in users(:dave)

    assert_no_difference -> { Note.count } do
      post notes_url, params: { note: { title: "", body: "", tag_ids: [ tags(:home).id ] } }
    end

    assert_response :unprocessable_content
    props = react_props("NoteForm")
    assert_includes props["errors"], "Title can't be blank"
    assert_equal [ "home" ], props.dig("note", "tags").map { |tag| tag["name"] }
  end

  test "create requires note params" do
    sign_in users(:dave)

    post notes_url, params: { title: "no wrapper" }

    assert_response :bad_request
  end

  test "edit renders the form for an updater" do
    sign_in users(:bob)

    get edit_note_url(notes(:plan))

    assert_response :success
    props = react_props("NoteForm")
    assert_equal note_path(notes(:plan)), props["action"]
    assert_equal "patch", props["method"]
    assert_equal "Update Note", props["submit_label"]
    assert_equal [ "work" ], props.dig("note", "tags").map { |tag| tag["name"] }
  end

  test "edit refuses a reader" do
    sign_in users(:carol)

    get edit_note_url(notes(:plan))

    assert_redirected_to root_url
  end

  test "update saves changes and tags" do
    sign_in users(:bob)

    patch note_url(notes(:plan)), params: { note: { title: "Plan B", body: "Changed", tag_ids: [ "", tags(:home).id ] } }

    assert_redirected_to note_url(notes(:plan))
    notes(:plan).reload
    assert_equal "Plan B", notes(:plan).title
    assert_equal [ tags(:home) ], notes(:plan).tags
  end

  test "update clears tags when only the blank tag id is sent" do
    sign_in users(:alice)

    patch note_url(notes(:plan)), params: { note: { title: "Project plan", body: "x", tag_ids: [ "" ] } }

    assert_empty notes(:plan).reload.tags
    assert_equal 0, tags(:work).reload.notes_count
  end

  test "update re-renders the form with errors" do
    sign_in users(:alice)

    patch note_url(notes(:plan)), params: { note: { title: "" } }

    assert_response :unprocessable_content
    assert_includes react_props("NoteForm")["errors"], "Title can't be blank"
  end

  test "update refuses a reader" do
    sign_in users(:carol)

    patch note_url(notes(:plan)), params: { note: { title: "Hijacked" } }

    assert_redirected_to root_url
    assert_equal "Project plan", notes(:plan).reload.title
  end

  test "destroy by an owner" do
    sign_in users(:erin)

    assert_difference -> { Note.count }, -1 do
      delete note_url(notes(:plan))
    end

    assert_redirected_to notes_url
    assert_response :see_other
  end

  test "destroy refuses an updater" do
    sign_in users(:bob)

    assert_no_difference -> { Note.count } do
      delete note_url(notes(:plan))
    end

    assert_redirected_to root_url
  end
end
