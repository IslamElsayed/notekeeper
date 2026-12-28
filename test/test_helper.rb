ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase
    parallelize(workers: :number_of_processors)

    fixtures :all
  end
end

module ActionDispatch
  class IntegrationTest
    include Devise::Test::IntegrationHelpers

    # Props passed to a React component placeholder rendered with
    # ApplicationHelper#react_component.
    def react_props(component)
      element = css_select(%([data-react-component="#{component}"])).first
      assert element, "expected the page to render the #{component} component"
      JSON.parse(element["data-props"])
    end
  end
end
