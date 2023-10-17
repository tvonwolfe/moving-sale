class HomeController < ApplicationController
  def index
    redirect_to category_listings_path(Category.first)
  end
end
