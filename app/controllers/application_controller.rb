class ApplicationController < ActionController::Base
  include Authentication

  def index
    redirect_to :root
  end
end
