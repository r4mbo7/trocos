module Admin
  class MembersController < BaseController
    def index
      @members = User.order(:name)
    end

    def deactivate
      @user = User.find(params[:id])
      @user.update!(active: false)
      @user.provided_exchanges.where.not(status: [ :completed, :cancelled ]).update_all(status: :cancelled, cancelled_at: Time.current)
      @user.received_exchanges.where.not(status: [ :completed, :cancelled ]).update_all(status: :cancelled, cancelled_at: Time.current)
      redirect_to admin_members_path, notice: t("admin.members.deactivate.success", name: @user.name)
    end

    def reactivate
      @user = User.find(params[:id])
      @user.update!(active: true)
      redirect_to admin_members_path, notice: t("admin.members.reactivate.success", name: @user.name)
    end
  end
end
