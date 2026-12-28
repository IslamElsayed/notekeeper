module ApplicationHelper
  # Placeholder that app/javascript/application.js mounts a React component on.
  def react_component(name, props = {})
    tag.div(data: { react_component: name, props: props.to_json })
  end
end
