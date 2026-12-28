require "test_helper"

class NoteUserTest < ActiveSupport::TestCase
  test "roles map to the original integer values" do
    assert_equal({ "reader" => 0, "updater" => 1, "owner" => 2, "creator" => 3 }, NoteUser.roles)
  end

  test "an unknown role is a validation error, not an exception" do
    note_user = NoteUser.new(note: notes(:groceries), user: users(:dave), role: "admin")

    assert_not note_user.valid?
    assert_includes note_user.errors[:role], "is not included in the list"
  end

  test "requires a role" do
    note_user = NoteUser.new(note: notes(:groceries), user: users(:dave))

    assert_not note_user.valid?
  end

  test "can_edit? for updaters, owners and the creator" do
    assert_not note_users(:carol_plan).can_edit?
    assert note_users(:bob_plan).can_edit?
    assert note_users(:erin_plan).can_edit?
    assert note_users(:alice_plan).can_edit?
  end

  test "can_manage? for owners and the creator" do
    assert_not note_users(:carol_plan).can_manage?
    assert_not note_users(:bob_plan).can_manage?
    assert note_users(:erin_plan).can_manage?
    assert note_users(:alice_plan).can_manage?
  end

  test "a shared user can be removed" do
    assert note_users(:carol_plan).destroy
    assert_not NoteUser.exists?(note_users(:carol_plan).id)
  end

  test "the creator cannot be removed on their own" do
    note_user = note_users(:alice_plan)

    assert_not note_user.destroy
    assert_includes note_user.errors[:base], "The note's creator cannot be removed"
    assert NoteUser.exists?(note_user.id)
  end
end
