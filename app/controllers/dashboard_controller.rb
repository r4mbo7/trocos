class DashboardController < ApplicationController
  def show
    @listings = Current.session.user.listings.includes(:categories, interests: :user).recent
    @interest_counts = Interest.active.where(listing_id: @listings.select(:id)).group(:listing_id).count
    @pending_exchanges = Exchange.pending_for(Current.session.user)
      .where.not(status: :completed)
      .where.not(status: :cancelled)
      .includes(:provider, :receiver)
      .recent
    @interests = Current.session.user.interests.active.includes(listing: :user).order(created_at: :desc)
  end
end
