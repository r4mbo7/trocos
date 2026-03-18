class ListingsController < ApplicationController
  include Pagy::Method

  before_action :set_listing, only: [ :edit, :update, :destroy, :toggle ]
  before_action :authorize_listing!, only: [ :edit, :update, :destroy, :toggle ]

  def index
    listings = Listing.active.includes(:user, :categories).recent
    listings = listings.where(kind: params[:kind]) if params[:kind].present?
    listings = listings.joins(:categories).where(categories: { id: params[:category_id] }) if params[:category_id].present?
    @pagy, @listings = pagy(:offset, listings)
    @categories = Category.ordered
    @user_interest_listing_ids = Current.session&.user&.interests&.active&.pluck(:listing_id) || []
  end

  def my_listings
    @listings = Current.session.user.listings.includes(:categories, interests: :user).recent
    @interest_counts = Interest.active.where(listing_id: @listings.select(:id)).group(:listing_id).count
  end

  def new
    @listing = Current.session.user.listings.build
    @categories = Category.ordered
  end

  def create
    @listing = Current.session.user.listings.build(listing_params)
    if @listing.save
      redirect_to my_listings_path, notice: t("listings.create.success")
    else
      @categories = Category.ordered
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @categories = Category.ordered
  end

  def update
    if @listing.update(listing_params)
      redirect_to my_listings_path, notice: t("listings.update.success")
    else
      @categories = Category.ordered
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @listing.destroy
    redirect_to my_listings_path, notice: t("listings.destroy.success")
  end

  def toggle
    @listing.update!(active: !@listing.active?)
    redirect_to my_listings_path, notice: t(@listing.active? ? "listings.toggle.activated" : "listings.toggle.deactivated")
  end

  private

  def set_listing
    @listing = Listing.find(params[:id])
  end

  def authorize_listing!
    unless @listing.user_id == Current.session.user.id
      redirect_to listings_path, alert: t("listings.not_authorized")
    end
  end

  def listing_params
    params.require(:listing).permit(:title, :description, :kind, category_ids: [])
  end
end
