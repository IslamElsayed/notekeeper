# JSON endpoint the note form uses to add a tag by name. Returns the existing
# tag when one with that name already exists.
class TagsController < ApplicationController
  def create
    tag = Tag.find_or_initialize_by(name: params.expect(tag: [ :name ])[:name])
    created = tag.new_record?

    if tag.save
      render json: tag.as_json(only: %i[id name notes_count]), status: created ? :created : :ok
    else
      render json: { errors: tag.errors.full_messages }, status: :unprocessable_content
    end
  end
end
