module Admin
  class MembersController < BaseController
    include Pagy::Method

    def index
      @pagy, @members = pagy(:offset, User.order(:name))
    end

    def deactivate
      @user = User.find(params[:id])

      if @user == current_user
        redirect_to admin_members_path, alert: t("admin.members.deactivate.cannot_self")
        return
      end

      ActiveRecord::Base.transaction do
        @user.update!(active: false)
        @user.provided_exchanges.where.not(status: [ :completed, :cancelled ]).find_each do |exchange|
          exchange.update!(status: :cancelled, cancelled_at: Time.current)
        end
        @user.received_exchanges.where.not(status: [ :completed, :cancelled ]).find_each do |exchange|
          exchange.update!(status: :cancelled, cancelled_at: Time.current)
        end
      end

      redirect_to admin_members_path, notice: t("admin.members.deactivate.success", name: @user.name)
    end

    def reactivate
      @user = User.find(params[:id])
      @user.update!(active: true)
      redirect_to admin_members_path, notice: t("admin.members.reactivate.success", name: @user.name)
    end
  end
end
