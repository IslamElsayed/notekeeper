require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "notes lists every note the user can access" do
    assert_equal [ notes(:groceries), notes(:plan) ].sort_by(&:id), users(:bob).notes.sort_by(&:id)
    assert_empty users(:dave).notes
  end

  test "destroying a user destroys the notes they created" do
    plan_id = notes(:plan).id

    users(:alice).destroy!

    assert_not Note.exists?(plan_id)
    assert_not NoteUser.exists?(note_id: plan_id)
    assert_equal 0, tags(:work).reload.notes_count
  end

  test "destroying a user removes their access to other notes" do
    users(:carol).destroy!

    assert Note.exists?(notes(:plan).id)
    assert_equal %w[alice@example.com bob@example.com erin@example.com], notes(:plan).users.map(&:email).sort
  end
end
