require "test_helper"

class NoteTest < ActiveSupport::TestCase
  test "requires a title and a body" do
    note = Note.new(creator: users(:alice))

    assert_not note.valid?
    assert_includes note.errors[:title], "can't be blank"
    assert_includes note.errors[:body], "can't be blank"
  end

  test "requires a creator when created" do
    note = Note.new(title: "t", body: "b")

    assert_not note.valid?
    assert_includes note.errors[:creator], "can't be blank"
  end

  test "does not require the creator again on update" do
    note = Note.find(notes(:plan).id)

    assert note.update(title: "New title")
  end

  test "adds the creator as a creator NoteUser" do
    note = Note.create!(title: "t", body: "b", creator: users(:dave))

    assert_equal [ [ users(:dave), "creator" ] ], note.note_users.map { |nu| [ nu.user, nu.role ] }
    assert_equal users(:dave), Note.find(note.id).creator
  end

  test "creator reads the creator NoteUser" do
    assert_equal users(:alice), notes(:plan).creator
    assert_equal users(:bob), notes(:groceries).creator
  end

  test "note_user_for returns the user's access, or nil" do
    assert_equal note_users(:bob_plan), notes(:plan).note_user_for(users(:bob))
    assert_nil notes(:plan).note_user_for(users(:dave))
    assert_nil notes(:plan).note_user_for(nil)
  end

  test "share gives a user access with a role" do
    note_user = notes(:groceries).share(users(:alice), "reader")

    assert_predicate note_user, :persisted?
    assert_predicate note_user, :reader?
    assert_includes notes(:groceries).users, users(:alice)
  end

  test "share refuses the creator role" do
    note_user = notes(:groceries).share(users(:alice), "creator")

    assert_not note_user.persisted?
    assert_includes note_user.errors[:role], "creator cannot be shared"
  end

  test "share refuses an unknown role" do
    note_user = notes(:groceries).share(users(:alice), "admin")

    assert_not note_user.persisted?
    assert_includes note_user.errors[:role], "is not included in the list"
  end

  test "share refuses a user who already has access" do
    note_user = notes(:plan).share(users(:carol), "owner")

    assert_not note_user.persisted?
    assert_includes note_user.errors[:user_id], "already has access to this note"
  end

  test "share refuses a missing user" do
    note_user = notes(:plan).share(nil, "reader")

    assert_not note_user.persisted?
    assert_includes note_user.errors[:user], "must exist"
  end

  test "tagging and untagging keeps tag counts in step" do
    note = notes(:groceries)

    note.update!(tag_ids: [ tags(:work).id, tags(:home).id ])
    assert_equal [ 2, 1 ], [ tags(:work).reload.notes_count, tags(:home).reload.notes_count ]

    note.update!(tag_ids: [ tags(:home).id ])
    assert_equal [ 1, 1 ], [ tags(:work).reload.notes_count, tags(:home).reload.notes_count ]

    note.update!(tag_ids: [ "" ])
    assert_empty note.reload.tags
    assert_equal 0, tags(:home).reload.notes_count
  end

  test "creating a note with tags counts them" do
    Note.create!(title: "t", body: "b", creator: users(:dave), tag_ids: [ tags(:home).id ])

    assert_equal 1, tags(:home).reload.notes_count
  end

  test "destroying a note removes its access and tags and updates tag counts" do
    note = notes(:plan)

    assert_difference -> { NoteUser.count } => -4, -> { NoteTag.count } => -1 do
      note.destroy!
    end
    assert_equal 0, tags(:work).reload.notes_count
  end
end
