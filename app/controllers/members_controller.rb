class MembersController < ApplicationController
  include Pagy::Method

  def index
    @pagy, @members = pagy(:offset, User.active.order(:name))
  end

  def show
    @member = User.active.find(params[:id])
    @listings = @member.listings.active.includes(:categories).recent
  end
end
