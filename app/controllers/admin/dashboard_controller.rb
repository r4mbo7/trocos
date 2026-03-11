module Admin
  class DashboardController < BaseController
    def show
      @total_members = User.active.count
      @total_exchanges = Exchange.completed.count
      @total_hours = Exchange.completed.sum(:hours)
      @pending_exchanges = Exchange.where.not(status: [ :completed, :cancelled ]).count
    end
  end
end
