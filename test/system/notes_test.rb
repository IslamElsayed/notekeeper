require "application_system_test_case"

class NotesTest < ApplicationSystemTestCase
  test "signing in shows the user's notes and signing out returns to the login page" do
    sign_in_as users(:carol)

    assert_selector "h1", text: "Notes"
    assert_text "Project plan"
    assert_no_link "Edit"
    assert_no_button "Destroy"

    click_on "Log out"
    assert_current_path new_user_session_path
  end

  test "creating a note with an existing and a new tag" do
    sign_in_as users(:dave)

    click_on "New Note"
    fill_in "Title", with: "Trip"
    fill_in "Body", with: "Pack bags"
    fill_in "Tags", with: "work"
    find_field("Tags").send_keys(:enter)
    fill_in "Tags", with: "travel"
    click_on "Add tag"
    assert_selector ".tag", text: "travel"
    assert_selector ".tag", text: "work"
    click_on "Create Note"

    assert_text "Note was successfully created."
    assert_text "Trip"
    assert_text "work (2 notes)"
    assert_text "travel (1 notes)"
    assert_text "dave@example.com"
  end

  test "creating a note without a title shows the errors" do
    sign_in_as users(:dave)

    visit new_note_path
    fill_in "Body", with: "No title"
    click_on "Create Note"

    assert_text "1 error(s) prohibited this note from being saved"
    assert_text "Title can't be blank"
  end

  test "updating a note and removing its tag" do
    sign_in_as users(:bob)

    visit edit_note_path(notes(:plan))
    fill_in "Title", with: "Revised plan"
    click_on "Remove tag work"
    assert_no_selector ".tag"
    click_on "Update Note"

    assert_text "Note was successfully updated."
    assert_text "Revised plan"
    assert_no_text "work ("
  end

  test "sharing a note and revoking access" do
    sign_in_as users(:alice)

    visit note_path(notes(:plan))
    select "dave@example.com", from: "User"
    select "updater", from: "Role"
    click_on "Invite"

    assert_text "Note was successfully shared."
    within("tr", text: "dave@example.com") { assert_text "updater" }

    within("tr", text: "carol@example.com") do
      accept_confirm { click_on "Remove" }
    end

    assert_text "Access was successfully revoked."
    assert_no_selector "td", text: "carol@example.com"
  end

  test "destroying a note from the index" do
    sign_in_as users(:bob)

    within("tr", text: "Groceries") do
      accept_confirm { click_on "Destroy" }
    end

    assert_text "Note was successfully destroyed."
    assert_no_text "Groceries"
  end
end
