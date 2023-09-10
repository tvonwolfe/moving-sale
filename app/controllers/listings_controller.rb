# frozen_string_literal: true

class ListingsController < ApplicationController
  include ActiveStorage::SetCurrent

  before_action :set_listing, only: %i[show edit update destroy publish unpublish]
  before_action :set_category, only: %i[index create]
  before_action :authorize!, except: %i[index show]

  # GET /listings or /listings.json
  def index
    @listings = if @category.present?
                  Listing.where(category: @category)
                else
                  Listing.all
                end
    logged_in? ? @listings : @listings.published
  end

  def publish
    @listing.update(is_published: true)
    redirect_to category_listings_url(@listing.category)
  end

  def unpublish
    @listing.update(is_published: false)
    redirect_to category_listings_url(@listing.category)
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
        format.html { redirect_to listing_url(@listing), notice: 'Listing was successfully created.' }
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
        format.html { redirect_to listing_url(@listing), notice: 'Listing was successfully updated.' }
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

    respond_to do |format|
      format.html { redirect_to listings_url, notice: 'Listing was successfully destroyed.' }
      format.json { head :no_content }
    end
  end

  private

  # Use callbacks to share common setup or constraints between actions.
  def set_listing
    @listing = Listing.find(params[:id])
  end

  def set_category
    @category = Category.find_or_create_by!(name: category_params[:category_name])
  end

  # Only allow a list of trusted parameters through.
  def listing_params
    params.require(:listing).permit(:title, :price, :description, images: [])
  end

  def category_params
    params[:category_name] = params.dig(:listing, :category_name) unless params.key? :category_name
    params.permit(:category_name)
  end
end
