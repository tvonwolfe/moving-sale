# frozen_string_literal: true

class ListingsController < ApplicationController
  include ActiveStorage::SetCurrent

  before_action :set_listing, except: %i[index new create]
  before_action :set_category, only: :index
  before_action :find_or_create_category, only: :create
  before_action :authorize!, except: %i[index show]

  after_action :purge_empty_categories!, only: %i[update destroy]

  # GET /listings or /listings.json
  def index
    @listings = if @category.present?
                  listing_scope.where(category: @category)
                else
                  listing_scope
                end
  end

  def publish
    @listing.update(is_published: true)
    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to category_listings_url(@listing.category) }
    end
  end

  def unpublish
    @listing.update(is_published: false)
    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to category_listings_url(@listing.category) }
    end
  end

  def sold
    @listing.update(is_sold: true)
    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to category_listings_url(@listing.category) }
    end
  end

  def re_list
    @listing.update(is_sold: false)
    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to category_listings_url(@listing.category) }
    end
  end

  # GET /listings/1 or /listings/1.json
  def show; end

  # GET /listings/new
  def new
    @listing = Listing.new
  end

  # GET /listings/1/edit
  def edit; end

  # POST /listings or /listings.json
  def create
    @listing = Listing.new(**listing_params, is_published: false, category: @category)

    respond_to do |format|
      if @listing.save
        format.html do
          redirect_to category_listings_url(@category), notice: 'Listing was successfully created.'
        end
        format.json { render :show, status: :created, location: @listing }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @listing.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /listings/1 or /listings/1.json
  def update
    respond_to do |format|
      if @listing.update(listing_params)
        format.html do
          redirect_to category_listings_url(@listing.category), notice: 'Listing was successfully updated.'
        end
        format.json { render :show, status: :ok, location: @listing }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @listing.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /listings/1 or /listings/1.json
  def destroy
    @listing.destroy

    path = @listing.category.empty? ? :root : category_listings_url(@listing.category)

    respond_to do |format|
      format.html do
        redirect_to path, notice: 'Listing was successfully destroyed.'
      end
      format.turbo_stream
      format.json { head :no_content }
    end
  end

  private

  # Use callbacks to share common setup or constraints between actions.
  def set_listing
    @listing = listing_scope.find(params[:id])
  end

  def set_category
    @category = Category.find_by!(category_params)
  end

  def find_or_create_category
    @category = Category.find_or_create_by!(category_params)
  end

  # Only allow a list of trusted parameters through.
  def listing_params
    listing_params = params.require(:listing).permit(:title, :price, :strikethrough_price, :description, images: [])
    remove_blank_params!(listing_params) if action_name.to_sym == :update

    listing_params
  end

  def category_params
    params[:category_name] = params.dig(:listing, :category_name) unless params.key? :category_name
    { name: params[:category_name]&.gsub('-', ' ') }
  end

  def remove_blank_params!(param_list)
    param_list.each_key do |key|
      if param_list[key].blank? ||
         (param_list[key].is_a?(Array) && param_list[key].all?(&:blank?))
        param_list.delete(key)
      end
    end
  end

  def purge_empty_categories!
    Category.empty.destroy_all
  end

  def listing_scope
    Listing.public_send(logged_in? ? :all : :published)
  end
end
