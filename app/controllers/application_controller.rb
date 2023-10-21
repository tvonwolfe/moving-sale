# frozen_string_literal: true

class ApplicationController < ActionController::Base
  include Authentication

  rescue_from ActiveRecord::RecordNotFound, with: :redirect_to_root

  def redirect_to_root
    Rails.logger.warn(self.class.name) { 'Record not found, redirecting to root' }
    redirect_to :root
  end
end
