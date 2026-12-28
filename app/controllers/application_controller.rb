class ApplicationController < ActionController::Base
  include Pundit::Authorization

  before_action :authenticate_user!, unless: :devise_controller?

  rescue_from Pundit::NotAuthorizedError, with: :not_authorized

  private
    def not_authorized
      redirect_back_or_to root_path, alert: "You are not authorized to perform this action."
    end
end
