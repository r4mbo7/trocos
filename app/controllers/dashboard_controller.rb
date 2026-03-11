class DashboardController < ApplicationController
  def show
    @pending_exchanges = Exchange.pending_for(Current.session.user)
      .where.not(status: :completed)
      .where.not(status: :cancelled)
      .includes(:provider, :receiver)
      .recent
  end
end
