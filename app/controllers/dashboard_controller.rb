class DashboardController < ApplicationController
  def show
    @pending_exchanges = Exchange.pending_for(Current.session.user)
      .where.not(status: :completed)
      .where.not(status: :cancelled)
      .includes(:provider, :receiver)
      .recent
    @interests = Current.session.user.interests.active.includes(listing: :user).order(created_at: :desc)
  end
end
