require "test_helper"

class NoteUsersControllerTest < ActionDispatch::IntegrationTest
  test "redirects to sign in when signed out" do
    post note_note_users_url(notes(:plan)), params: { note_user: { user_id: users(:dave).id, role: "reader" } }

    assert_redirected_to new_user_session_url
  end

  test "an owner shares the note" do
    sign_in users(:erin)

    assert_difference -> { notes(:plan).note_users.count }, 1 do
      post note_note_users_url(notes(:plan)), params: { note_user: { user_id: users(:dave).id, role: "updater" } }
    end

    assert_redirected_to note_url(notes(:plan))
    assert_predicate notes(:plan).note_user_for(users(:dave)), :updater?
    follow_redirect!
    assert_select ".notice", "Note was successfully shared."
  end

  test "sharing with the creator role is refused" do
    sign_in users(:alice)

    assert_no_difference -> { NoteUser.count } do
      post note_note_users_url(notes(:plan)), params: { note_user: { user_id: users(:dave).id, role: "creator" } }
    end

    assert_redirected_to note_url(notes(:plan))
    assert_equal "Role creator cannot be shared", flash[:alert]
  end

  test "sharing with an unknown user is refused" do
    sign_in users(:alice)

    assert_no_difference -> { NoteUser.count } do
      post note_note_users_url(notes(:plan)), params: { note_user: { user_id: 0, role: "reader" } }
    end

    assert_equal "User must exist", flash[:alert]
  end

  test "an updater cannot share the note" do
    sign_in users(:bob)

    assert_no_difference -> { NoteUser.count } do
      post note_note_users_url(notes(:plan)), params: { note_user: { user_id: users(:dave).id, role: "reader" } }
    end

    assert_redirected_to root_url
  end

  test "an owner revokes access" do
    sign_in users(:erin)

    assert_difference -> { notes(:plan).note_users.count }, -1 do
      delete note_note_user_url(notes(:plan), note_users(:carol_plan))
    end

    assert_redirected_to note_url(notes(:plan))
    assert_equal "Access was successfully revoked.", flash[:notice]
  end

  test "the creator's access cannot be revoked" do
    sign_in users(:erin)

    assert_no_difference -> { NoteUser.count } do
      delete note_note_user_url(notes(:plan), note_users(:alice_plan))
    end

    assert_redirected_to note_url(notes(:plan))
    assert_equal "The note's creator cannot be removed", flash[:alert]
  end

  test "revoking uses the note's own access records" do
    sign_in users(:bob)

    delete note_note_user_url(notes(:groceries), note_users(:carol_plan))

    assert_response :not_found
    assert NoteUser.exists?(note_users(:carol_plan).id)
  end

  test "a reader cannot revoke access" do
    sign_in users(:carol)

    assert_no_difference -> { NoteUser.count } do
      delete note_note_user_url(notes(:plan), note_users(:bob_plan))
    end

    assert_redirected_to root_url
  end
end
