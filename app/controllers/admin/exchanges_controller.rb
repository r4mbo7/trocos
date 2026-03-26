module Admin
  class ExchangesController < BaseController
    include Pagy::Method

    def index
      @pagy, @exchanges = pagy(:offset, Exchange.includes(:provider, :receiver, :listing).recent)
    end
  end
end
