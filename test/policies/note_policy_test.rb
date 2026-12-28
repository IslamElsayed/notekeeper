require "test_helper"

class NotePolicyTest < ActiveSupport::TestCase
  # [show?, update?, destroy?, share?] for each user on the "plan" note.
  EXPECTED = {
    alice: [ true, true, true, true ],     # creator
    erin: [ true, true, true, true ],      # owner
    bob: [ true, true, false, false ],     # updater
    carol: [ true, false, false, false ],  # reader
    dave: [ false, false, false, false ]   # no access
  }.freeze

  EXPECTED.each do |name, (show, update, destroy, share)|
    test "permissions for #{name}" do
      policy = NotePolicy.new(users(name), notes(:plan))

      assert_equal [ show, update, update, destroy, share ],
                   [ policy.show?, policy.update?, policy.edit?, policy.destroy?, policy.share? ]
    end
  end

  test "denies everything without a user" do
    policy = NotePolicy.new(nil, notes(:plan))

    assert_equal [ false, false, false ], [ policy.show?, policy.update?, policy.destroy? ]
  end
end
