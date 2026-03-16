class InterestsController < ApplicationController
  before_action :set_listing, only: [ :new, :create ]

  def new
    @interest = @listing.interests.build
  end

  def create
    existing = @listing.interests.find_by(user: current_user)
    if existing&.active?
      redirect_to listings_path, notice: t("interests.create.already_interested")
      return
    end

    if existing&.withdrawn?
      existing.update!(status: :active, message: interest_params[:message])
      InterestNotificationJob.perform_later(existing)
      redirect_to listings_path, notice: t("interests.create.success")
      return
    end

    @interest = @listing.interests.build(interest_params)
    @interest.user = current_user

    if @interest.save
      InterestNotificationJob.perform_later(@interest)
      redirect_to listings_path, notice: t("interests.create.success")
    else
      render :new, status: :unprocessable_entity
    end
  end

  def withdraw
    @interest = current_user.interests.active.find(params[:id])
    @interest.withdrawn!
    redirect_to root_path, notice: t("interests.withdraw.success")
  end

  def dismiss
    @interest = Interest.active.joins(:listing).where(listings: { user_id: current_user.id }).find(params[:id])
    @interest.dismissed!
    redirect_to my_listings_path, notice: t("interests.dismiss.success")
  end

  private

  def set_listing
    @listing = Listing.active.find(params[:listing_id])
  end

  def current_user
    Current.session.user
  end

  def interest_params
    params.fetch(:interest, {}).permit(:message)
  end
end
