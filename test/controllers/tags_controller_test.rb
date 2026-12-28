require "test_helper"

class TagsControllerTest < ActionDispatch::IntegrationTest
  test "requires sign in" do
    post tags_url, params: { tag: { name: "new" } }, as: :json

    assert_response :unauthorized
  end

  test "creates a tag" do
    sign_in users(:alice)

    assert_difference -> { Tag.count }, 1 do
      post tags_url, params: { tag: { name: " travel " } }, as: :json
    end

    assert_response :created
    assert_equal({ "id" => Tag.last.id, "name" => "travel", "notes_count" => 0 }, response.parsed_body)
  end

  test "returns the existing tag with the same name" do
    sign_in users(:alice)

    assert_no_difference -> { Tag.count } do
      post tags_url, params: { tag: { name: "work" } }, as: :json
    end

    assert_response :ok
    assert_equal tags(:work).id, response.parsed_body["id"]
  end

  test "rejects a blank name" do
    sign_in users(:alice)

    post tags_url, params: { tag: { name: "" } }, as: :json

    assert_response :unprocessable_content
    assert_equal [ "Name can't be blank" ], response.parsed_body["errors"]
  end
end
