module Admin
  class SettingsController < BaseController
    def edit
      @installation = Installation.instance
    end

    def update
      @installation = Installation.instance
      if @installation.update(settings_params)
        redirect_to edit_admin_settings_path, notice: t("admin.settings.update.success")
      else
        render :edit, status: :unprocessable_entity
      end
    end

    private

    def settings_params
      params.require(:installation).permit(:site_name, :site_url, :seed_balance)
    end
  end
end
