module Admin
  class ExchangesController < BaseController
    def index
      @exchanges = Exchange.includes(:provider, :receiver, :listing).recent
    end
  end
end
