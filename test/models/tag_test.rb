require "test_helper"

class TagTest < ActiveSupport::TestCase
  test "requires a name" do
    assert_not Tag.new(name: " ").valid?
  end

  test "requires a unique name" do
    tag = Tag.new(name: "work")

    assert_not tag.valid?
    assert_includes tag.errors[:name], "has already been taken"
  end

  test "strips surrounding whitespace from the name" do
    assert_equal "travel", Tag.create!(name: "  travel ").name
    assert_equal tags(:work), Tag.find_by(name: " work ")
  end

  test "notes_count starts at zero" do
    assert_equal 0, Tag.create!(name: "new").notes_count
  end

  test "destroying a tag removes it from notes" do
    tags(:work).destroy!

    assert_empty notes(:plan).reload.tags
  end
end
